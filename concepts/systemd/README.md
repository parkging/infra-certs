# systemd (unit, target, 의존성, journald, timer)

## 핵심 모델

systemd는 PID 1로서 **unit** 단위로 시스템을 관리한다. unit은 "무엇을"과 "무엇과의 관계"를 선언한 파일이다.

| unit 종류 | 예 | 용도 |
|---|---|---|
| `.service` | `sshd.service` | 프로세스 |
| `.socket` | `sshd.socket` | 소켓 활성화 |
| `.target` | `multi-user.target` | unit 묶음, 동기화 지점 |
| `.mount` / `.automount` | `home.mount` | 마운트 (fstab에서 자동 생성) |
| `.timer` | `dnf-makecache.timer` | 예약 실행 |
| `.slice` / `.scope` | `user.slice` | cgroup 트리 → [cgroups](../cgroups-namespaces/README.md) |
| `.path` | | 파일 변경 감시 |

### 의존성과 순서는 별개다

- **의존성** (`Wants=`, `Requires=`, `BindsTo=`): 같이 켜야 하는가
- **순서** (`After=`, `Before=`): 같이 켜질 때 누가 먼저인가
- `Requires=b`만 쓰고 `After=b`를 안 쓰면 둘이 **동시에** 시작된다. 대부분 둘 다 필요하다.
- `WantedBy=multi-user.target` (`[Install]`): `systemctl enable` 시 `multi-user.target.wants/`에 심볼릭 링크를 만든다는 뜻.

### unit 파일 우선순위 (높은 것 우선)

```
/etc/systemd/system/          관리자 설정 (여기에 쓴다)
/run/systemd/system/          런타임 생성
/usr/lib/systemd/system/      패키지 제공 (직접 수정 금지)
```

부분 수정은 drop-in: `systemctl edit foo.service` → `/etc/systemd/system/foo.service.d/override.conf`.

## 주요 명령·파일

| 목적 | 명령 |
|---|---|
| 상태 | `systemctl status <u>`, `systemctl is-active/is-enabled/is-failed <u>` |
| 시작·중지·재시작·재로딩 | `systemctl start/stop/restart/reload <u>` |
| 부팅 시 자동 시작 | `systemctl enable --now <u>`, `disable --now` |
| 아예 못 켜게 | `systemctl mask <u>` / `unmask` |
| 실패한 unit | `systemctl --failed`, `systemctl reset-failed` |
| unit 파일·drop-in 보기 | `systemctl cat <u>` |
| 의존성 트리 | `systemctl list-dependencies <u>`, `--reverse` |
| unit 파일 검증 | `systemd-analyze verify /etc/systemd/system/foo.service` |
| 파일 수정 후 반영 | `systemctl daemon-reload` |
| 로그 | `journalctl -u <u> -b`, `-f`, `-p err`, `--since "10 min ago"` |
| timer 목록 | `systemctl list-timers --all` |
| 일회성 실행 | `systemd-run --on-active=5m /usr/bin/foo` |
| 리소스 사용 | `systemd-cgtop`, `systemctl status`의 Memory/CPU 줄 |

### 최소 서비스 + 타이머 예

```ini
# /etc/systemd/system/backup.service
[Unit]
Description=Nightly backup
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/backup.sh
```

```ini
# /etc/systemd/system/backup.timer
[Unit]
Description=Run backup daily

[Timer]
OnCalendar=*-*-* 02:00:00
Persistent=true          # 꺼져 있던 동안 놓친 실행을 부팅 후 수행

[Install]
WantedBy=timers.target
```

```bash
systemctl daemon-reload && systemctl enable --now backup.timer
systemd-analyze calendar "*-*-* 02:00:00"   # 다음 실행 시각 확인
```

### journald 영구 저장 (EX200)

```bash
mkdir -p /var/log/journal          # 또는 /etc/systemd/journald.conf 에 Storage=persistent
systemctl restart systemd-journald
journalctl --list-boots
```

## 자주 망가지는 지점과 복구

| 증상 | 확인 | 흔한 원인 |
|---|---|---|
| `start`는 되는데 재부팅 후 안 뜸 | `is-enabled` | enable 안 함, `[Install]` 섹션 없음 |
| `Unit not found` | `systemctl cat` | 파일명 오타, `daemon-reload` 안 함 |
| `status=203/EXEC` | `journalctl -u` | ExecStart 경로 오류, 실행 권한 없음, SELinux 라벨 |
| `status=217/USER` | | `User=`에 없는 사용자 |
| 계속 재시작 후 `start-limit-hit` | `systemctl show -p NRestarts` | 근본 원인 해결 후 `reset-failed` |
| `Type=forking`인데 바로 죽은 것으로 보임 | | 실제로는 `Type=simple`/`notify`가 맞음 |
| unit이 `masked` | `systemctl status` | `unmask` |
| 의존 unit 실패로 연쇄 실패 | `list-dependencies` | `Requires=` 대상 실패 → `Wants=`로 완화할지 판단 |

## 튜닝 포인트

- 리소스 제한은 unit에 직접: `CPUQuota=`, `MemoryMax=`, `MemoryHigh=`, `IOWeight=`, `TasksMax=` → [cgroups](../cgroups-namespaces/README.md)
- 슬라이스로 묶어서 그룹 단위 제한: `Slice=batch.slice`
- `systemd-analyze blame`으로 부팅 지연 서비스 확인

## K8s 노드에서는

- kubelet은 systemd 서비스다. kubeadm 설치 시 `/usr/lib/systemd/system/kubelet.service.d/10-kubeadm.conf` drop-in이 실제 인자를 넣는다.
  - `systemctl cat kubelet`으로 전체 확인, `/var/lib/kubelet/config.yaml`, `/var/lib/kubelet/kubeadm-flags.env`와 함께 본다.
- kubelet이 crash loop → `journalctl -u kubelet -b --no-pager | tail -50`. 흔한 원인: swap 켜짐, cgroup driver 불일치, 인증서 만료, config 경로 오타.
- containerd도 systemd 서비스 (`/etc/containerd/config.toml`의 `SystemdCgroup = true`).
- 컨트롤 플레인 구성요소(apiserver, etcd 등)는 systemd unit이 아니라 kubelet이 띄우는 **static pod** (`/etc/kubernetes/manifests/`).

## 관련 실습

- [systemd/broken-unit](../../labs/systemd/broken-unit/README.md)
- [k8s/kubelet-down](../../labs/k8s/kubelet-down/README.md)
- [systemd/timer-cron](../../labs/systemd/timer-cron/README.md)
- [k8s/apiserver-broken](../../labs/k8s/apiserver-broken/README.md)
