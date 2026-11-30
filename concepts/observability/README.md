# 관측 도구 (로그, 메트릭, 추적)

## 핵심 모델

문제를 볼 때는 **USE 방법**(Brendan Gregg)으로 자원마다 세 가지를 본다.

| | Utilization (사용률) | Saturation (포화·대기) | Errors |
|---|---|---|---|
| CPU | `mpstat`, `top` %us/%sy | run queue `vmstat r`, `runqlat`, PSI cpu | |
| 메모리 | `free`, `/proc/meminfo` | swap in/out `vmstat si/so`, PSI memory | OOM `journalctl -k` |
| 디스크 | `iostat %util` | `iostat aqu-sz`, `await`, PSI io | `dmesg`, SMART |
| 네트워크 | `sar -n DEV` | 드롭 `ip -s link`, `nstat` 재전송 | `ethtool -S` 오류 |

그다음 애플리케이션 단계: 시스템 콜(`strace`), 라이브러리(`ltrace`, `ldd`), 메모리(`valgrind`), 커널 이벤트(eBPF, SystemTap).

## 로그

| 목적 | 명령 |
|---|---|
| 이번 부팅의 오류 | `journalctl -b -p err` |
| 서비스별 | `journalctl -u sshd --since today` |
| 커널 | `journalctl -k`, `dmesg -T` |
| 이전 부팅 | `journalctl -b -1` (영구 저널 필요) |
| 필드 검색 | `journalctl _PID=1234`, `_COMM=sshd` |
| 감사 로그 | `ausearch -m USER_LOGIN -ts today`, `aureport` |
| 중앙 수집 (EX342) | rsyslog 송신: `/etc/rsyslog.d/remote.conf`에 `*.* @@logsrv:514` / 수신: `module(load="imtcp")`, `input(type="imtcp" port="514")` + 방화벽 |

## 시스템 메트릭

| 도구 | 용도 |
|---|---|
| `top`/`htop`, `ps -eo pid,ppid,%cpu,%mem,cmd --sort=-%cpu` | 프로세스 |
| `vmstat 1` | CPU·메모리·스왑·I/O 개요 |
| `mpstat -P ALL 1` | CPU별 |
| `iostat -xz 1` | 디스크별 (`r_await`, `w_await`, `%util`) |
| `pidstat -u -r -d 1` | 프로세스별 CPU·메모리·I/O |
| `sar` | sysstat 이력. `sar -u`, `-r`, `-b`, `-n DEV`, `-f /var/log/sa/saDD` |
| `free -h`, `/proc/meminfo` | 메모리 |
| `/proc/pressure/*` | PSI |

### Performance Co-Pilot (PCP, EX442)

```bash
dnf install -y pcp pcp-system-tools
systemctl enable --now pmcd pmlogger
pminfo | grep -i disk          # 메트릭 이름
pmval -t 2 kernel.all.load     # 값 하나 추적
pmstat                          # vmstat 비슷
pmrep :vmstat                   # 미리 정의된 리포트
pcp atop                        # 대화형
# 아카이브 재생: /var/log/pcp/pmlogger/<host>/ → pmrep -a <archive> ...
```

### Web console (Cockpit, EX342)

```bash
dnf install -y cockpit cockpit-pcp
systemctl enable --now cockpit.socket
firewall-cmd --add-service=cockpit --permanent && firewall-cmd --reload
# https://<host>:9090
```

### AIDE (파일 무결성, EX342)

```bash
dnf install -y aide
aide --init && mv /var/lib/aide/aide.db.new.gz /var/lib/aide/aide.db.gz
aide --check
# 감시 대상: /etc/aide.conf
```

## 애플리케이션 진단 (EX342)

| 증상 | 도구 |
|---|---|
| 실행 즉시 실패 `error while loading shared libraries` | `ldd /usr/bin/app`, `dnf provides '*/libfoo.so.1'`, `ldconfig -p` |
| 무엇을 열다 실패하나 | `strace -f -e trace=file,network -o /tmp/s.txt app` |
| 어디서 시간이 가나 | `strace -c`, `ltrace -c`, `perf top`, `perf record -g` |
| 메모리 누수 | `valgrind --leak-check=full app`, `pmap -x <pid>`, `/proc/<pid>/status`의 VmRSS 추이 |
| 크래시 | `coredumpctl list`, `coredumpctl gdb <pid>` |
| 패키지 파일 변조 | `rpm -Va`, `rpm -V <pkg>` (`S`크기 `5`해시 `M`모드 `T`시간) |
| RPM DB 손상 | `rpmdb --rebuilddb` (먼저 `/var/lib/rpm` 백업) |

## 커널 크래시·정보 수집 (EX342)

```bash
# kdump
dnf install -y kexec-tools
kdumpctl estimate              # 필요한 crashkernel 크기
grubby --update-kernel=ALL --args="crashkernel=auto"   # 버전에 따라 값 다름. 실습 VM에서 확인
systemctl enable --now kdump
kdumpctl status
echo c > /proc/sysrq-trigger   # 테스트 크래시 (실습 VM에서만!)
ls /var/crash/
# 분석: crash /usr/lib/debug/lib/modules/<ver>/vmlinux /var/crash/<dir>/vmcore

# 지원 요청용 정보
sos report --batch
```

## eBPF / SystemTap (EX442)

```bash
dnf install -y bcc-tools bpftrace
/usr/share/bcc/tools/execsnoop       # 새 프로세스
/usr/share/bcc/tools/opensnoop       # 파일 열기
/usr/share/bcc/tools/biolatency      # 블록 I/O 지연 히스토그램
/usr/share/bcc/tools/runqlat         # 스케줄러 대기
/usr/share/bcc/tools/tcpretrans      # TCP 재전송
bpftrace -e 'tracepoint:syscalls:sys_enter_openat { @[comm] = count(); }'

dnf install -y systemtap && stap-prep
stap -v -e 'probe vfs.read { printf("%s\n", execname()); exit() }'
```

## K8s 노드에서는

- 클러스터 레벨: `kubectl top node/pod` (metrics-server), `kubectl get events --sort-by=.lastTimestamp`, `kubectl describe`.
- 컨테이너 로그: `kubectl logs <pod> -c <c> --previous`, 노드에서는 `/var/log/pods/`, `crictl logs`.
- 노드 레벨: 이 문서의 도구 그대로. 컨테이너 프로세스도 호스트에서 보이는 일반 프로세스다 (`crictl inspect`로 PID 확인 → `nsenter`, `strace -p`).
- `crictl ps -a`, `crictl pods`, `crictl stats`.

## 관련 실습

- [observability/missing-library](../../labs/observability/missing-library/README.md)
