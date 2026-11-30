# 커널 튜닝 (sysctl, tuned, 부트 파라미터, 메모리, NUMA)

## 핵심 모델

커널 동작을 바꾸는 손잡이는 네 군데다.

| 위치 | 언제 적용 | 영구화 |
|---|---|---|
| `/proc/sys/*` (sysctl) | 즉시 | `/etc/sysctl.d/*.conf` |
| `/sys/*` (장치·서브시스템 속성) | 즉시 | udev 규칙, tuned, systemd-tmpfiles |
| 커널 모듈 파라미터 | 모듈 로드 시 | `/etc/modprobe.d/*.conf` |
| 커널 부트 인자 | 부팅 시 | `grubby --args`, tuned `[bootloader]` |

**tuned**는 이 네 가지를 프로파일로 묶어 적용하는 데몬이다. 직접 sysctl 파일을 흩뿌리기보다 프로파일 하나로 관리하는 게 시험·실무 모두에서 낫다.

> 원칙: **측정 → 가설 → 한 번에 하나만 변경 → 재측정.** 측정 도구는 [observability](../observability/README.md).

## 주요 명령·파일

### sysctl

```bash
sysctl -a | grep dirty
sysctl -w vm.swappiness=10                 # 즉시 (재부팅 시 원복)
echo 'vm.swappiness = 10' > /etc/sysctl.d/90-lab.conf
sysctl --system                            # 모든 설정 파일 다시 적용
```

### 모듈 파라미터

```bash
modinfo -p <mod>                           # 받을 수 있는 파라미터
cat /sys/module/<mod>/parameters/<p>       # 현재 값
echo 'options <mod> <p>=<v>' > /etc/modprobe.d/<mod>.conf
# 루트 FS용 모듈이면 dracut -f 로 initramfs에도 반영
```

### tuned

```bash
tuned-adm list
tuned-adm active
tuned-adm recommend
tuned-adm profile throughput-performance
tuned-adm verify                           # 설정이 실제로 적용됐는지
```

사용자 프로파일:

```ini
# /etc/tuned/profiles/lab-db/tuned.conf     (RHEL 10 경로. 구버전은 /etc/tuned/<name>/)
[main]
summary=DB 서버 실습용
include=throughput-performance

[sysctl]
vm.swappiness=10
vm.dirty_background_ratio=5

[vm]
transparent_hugepages=never

[disk]
elevator=mq-deadline

[bootloader]
cmdline=+hugepagesz=2M hugepages=512
```

> 사용자 프로파일 디렉터리 경로는 RHEL 10.2 VM에서 `rpm -ql tuned | grep profiles`로 확인할 것.

## 메모리 (EX442)

| 항목 | 손잡이 | 메모 |
|---|---|---|
| 스왑 경향 | `vm.swappiness` (0–200) | 낮을수록 페이지 캐시를 먼저 버림 |
| overcommit | `vm.overcommit_memory` (0 휴리스틱, 1 항상 허용, 2 엄격), `vm.overcommit_ratio`, `vm.overcommit_kbytes` | 2일 때 `CommitLimit` (`/proc/meminfo`) |
| dirty page | `vm.dirty_ratio`, `vm.dirty_background_ratio` (또는 `*_bytes`), `vm.dirty_expire_centisecs`, `vm.dirty_writeback_centisecs` | 쓰기 버스트 vs 지연 |
| 정적 hugepages | `vm.nr_hugepages`, `/sys/kernel/mm/hugepages/hugepages-2048kB/nr_hugepages`, 부트 인자 `hugepages=` | `grep Huge /proc/meminfo`. 1G는 부팅 시 예약 권장 |
| THP | `/sys/kernel/mm/transparent_hugepage/enabled` (always/madvise/never) | DB는 보통 never/madvise |
| SysV 공유 메모리 | `kernel.shmmax`, `kernel.shmall`, `kernel.shmmni`, 세마포어 `kernel.sem` | `ipcs -l` |
| 캐시 회수 | `vm.vfs_cache_pressure`, `vm.min_free_kbytes` | |

### NUMA

```bash
numactl --hardware                        # 노드, 거리, 노드별 메모리
numastat -m / numastat -p <pid>           # 노드별 사용량, 원격 접근
numactl --cpunodebind=0 --membind=0 app   # 노드 고정 실행
dnf install numad && systemctl enable --now numad   # 자동 배치 데몬
```

systemd 서비스는 `NUMAPolicy=`, `NUMAMask=`, `CPUAffinity=` 로 고정.

## CPU·스케줄러

| 항목 | 명령/손잡이 |
|---|---|
| 우선순위 | `nice -n 10 cmd`, `renice -n -5 -p <pid>` |
| 실시간 정책 | `chrt -f 50 cmd` (SCHED_FIFO), `chrt -p <pid>` |
| CPU 고정 | `taskset -c 2,3 cmd`, `taskset -pc <pid>` |
| 코어 격리 | 부트 인자 `isolcpus=`, `nohz_full=`, `rcu_nocbs=` / tuned `cpu-partitioning` |
| IRQ | `/proc/interrupts`, `/proc/irq/<n>/smp_affinity_list`, `irqbalance` |
| 주파수 | `cpupower frequency-info`, tuned가 governor 설정 |

## 분석 도구 (EX442 목록)

- `vmstat 1`, `mpstat -P ALL 1`, `iostat -xz 1`, `sar` (sysstat), `pidstat`
- PCP: `pmcd`, `pmlogger`, `pmrep`, `pmstat`, `pcp-atop`
- `valgrind --tool=memcheck|massif|cachegrind`
- SystemTap: `stap -e 'probe syscall.open { ... }'` (kernel-devel·debuginfo 필요)
- eBPF: `bcc-tools` (`/usr/share/bcc/tools/execsnoop`, `biolatency`, `runqlat`, `tcpretrans`), `bpftrace`

자세히는 [observability](../observability/README.md).

## 자주 망가지는 지점과 복구

- sysctl 파일 이름 순서: 나중에 읽히는 파일이 이긴다. `sysctl --system` 출력에서 순서 확인.
- tuned가 내 sysctl을 덮어씀 → 값을 tuned 프로파일로 옮긴다.
- hugepages를 너무 많이 예약 → 일반 메모리 부족·OOM. 부트 인자라면 GRUB에서 한 번 지우고 부팅.
- `vm.overcommit_memory=2` + 낮은 ratio → 프로세스 시작 실패 (`Cannot allocate memory`).

## K8s 노드에서는

- kubeadm 사전 sysctl: `net.ipv4.ip_forward=1`, `net.bridge.bridge-nf-call-iptables=1` (`/etc/sysctl.d/k8s.conf`).
- kubelet이 확인·설정하는 값: `vm.overcommit_memory=1`, `kernel.panic=10`, `kernel.panic_on_oops=1` (`protectKernelDefaults`).
- Pod 단위 sysctl: `securityContext.sysctls` (safe sysctl만 기본 허용, 나머지는 `allowedUnsafeSysctls`).
- hugepages를 노드에 미리 예약하면 `hugepages-2Mi` 리소스로 Pod에 할당된다.
- Topology Manager + CPU Manager로 NUMA 정렬.

## 관련 실습

- [kernel-tuning/tuned-custom-profile](../../labs/kernel-tuning/tuned-custom-profile/README.md)
- [kernel-tuning/sysctl-memory-net](../../labs/kernel-tuning/sysctl-memory-net/README.md)
