# cgroups v2와 namespaces (컨테이너의 실체)

## 핵심 모델

컨테이너 = **namespaces(무엇이 보이나)** + **cgroups(얼마나 쓸 수 있나)** + 파일시스템(overlay) + 보안(SELinux, seccomp, capabilities).

### namespaces

| 종류 | 격리 대상 | 확인 |
|---|---|---|
| pid | 프로세스 번호 | 컨테이너 안 PID 1 |
| net | 네트워크 장치·주소·경로·방화벽 | `ip netns`, `nsenter -n` |
| mnt | 마운트 테이블 | |
| uts | 호스트명 | |
| ipc | SysV IPC, POSIX 메시지 큐 | |
| user | UID/GID 매핑 | rootless podman |
| cgroup | cgroup 트리 뷰 | |
| time | 시계 오프셋 | |

```bash
lsns                              # 시스템의 모든 namespace
ls -l /proc/<pid>/ns/
nsenter -t <pid> -n ip a          # 그 프로세스의 net ns에서 명령 실행
unshare --pid --fork --mount-proc bash   # 직접 만들어보기
```

### cgroups v2 (RHEL 10은 v2 전용)

```
/sys/fs/cgroup/                       단일 계층 (unified)
├── cgroup.controllers                사용 가능한 컨트롤러: cpu io memory pids cpuset ...
├── system.slice/
│   └── sshd.service/                 systemd가 서비스마다 cgroup 생성
├── user.slice/
│   └── user-1000.slice/
└── kubepods.slice/                   kubelet (systemd cgroup driver)
    ├── kubepods-burstable.slice/
    └── kubepods-besteffort.slice/
```

- **systemd가 cgroup 트리의 주인**이다. 직접 `/sys/fs/cgroup`에 쓰기보다 systemd 속성으로 제어한다.
- 프로세스는 잎(leaf) 노드에만 둔다 (no internal process 규칙).

### 주요 컨트롤러 파일

| 파일 | 의미 |
|---|---|
| `cpu.weight` (1–10000, 기본 100) | 경합 시 상대 비율 |
| `cpu.max` (`quota period`, 예 `50000 100000`) | 절대 상한 (0.5 CPU) |
| `cpuset.cpus`, `cpuset.mems` | CPU·NUMA 노드 고정 |
| `memory.max` | 넘으면 OOM kill |
| `memory.high` | 넘으면 강하게 회수·스로틀 (kill은 안 함) |
| `memory.min` / `memory.low` | 보호 |
| `memory.swap.max` | |
| `io.weight`, `io.max` (`8:16 rbps=... wiops=...`) | I/O |
| `pids.max` | 포크 폭탄 방지 |
| `*.stat`, `*.pressure` | 통계, PSI(압박 지표) |

## 주요 명령·파일

| 목적 | 명령 |
|---|---|
| 트리 보기 | `systemd-cgls`, `systemctl status <u>` |
| 실시간 사용량 | `systemd-cgtop` |
| 영구 제한 | `systemctl set-property httpd.service CPUQuota=50% MemoryMax=512M` |
| 일시 제한 | `systemctl set-property --runtime ...` |
| 제한 걸고 실행 | `systemd-run -p MemoryMax=100M -p CPUQuota=20% --scope stress-ng ...` |
| 사용자 정의 slice | `/etc/systemd/system/batch.slice` + 서비스에 `Slice=batch.slice` |
| 프로세스 소속 | `cat /proc/<pid>/cgroup` |
| PSI | `cat /proc/pressure/{cpu,memory,io}` |
| OOM 기록 | `journalctl -k \| grep -i oom`, `memory.events` |

## 자주 망가지는 지점과 복구

| 증상 | 확인 |
|---|---|
| 서비스가 이유 없이 죽음 | `journalctl -k`에 oom-kill, `cat .../memory.events` (`oom_kill` 증가) |
| CPU 여유 있는데 느림 | `cpu.stat`의 `nr_throttled`, `throttled_usec` → `cpu.max`가 너무 낮음 |
| `fork: Resource temporarily unavailable` | `pids.max`, `TasksMax=` |
| 컨트롤러 파일이 없음 | 부모의 `cgroup.subtree_control`에 컨트롤러가 활성화 안 됨 |

## 튜닝 포인트 (EX442)

- 상대 배분(`CPUWeight=`)과 절대 상한(`CPUQuota=`)을 구분해서 쓴다. 상한은 지연 시간을 늘린다(스로틀).
- `MemoryHigh=`로 먼저 압박을 주고 `MemoryMax=`는 안전망으로.
- `AllowedCPUs=`, `AllowedMemoryNodes=`로 NUMA 고정 → [kernel-tuning](../kernel-tuning/README.md)
- PSI를 보고 병목 자원 판단.

## K8s 노드에서는

- **cgroup driver 일치**: kubelet `cgroupDriver: systemd` ↔ containerd `SystemdCgroup = true`. 불일치면 kubelet이 안 뜨거나 불안정.
- **QoS 클래스 → cgroup**:

| QoS | 조건 | cgroup 위치 |
|---|---|---|
| Guaranteed | 모든 컨테이너 requests = limits (cpu, memory) | `kubepods.slice/kubepods-pod<uid>.slice` |
| Burstable | requests 일부 설정 | `kubepods-burstable.slice/` |
| BestEffort | 아무것도 없음 | `kubepods-besteffort.slice/` |

- `resources.requests.cpu` → `cpu.weight`, `limits.cpu` → `cpu.max`, `limits.memory` → `memory.max`.
- 메모리 limit 초과 → 컨테이너 OOMKilled (`kubectl describe pod`의 Last State). 노드 전체 부족 → kubelet eviction.
- `kubeReserved`, `systemReserved`로 노드 데몬 몫을 떼어둔다.
- CPU Manager `static` 정책: Guaranteed + 정수 CPU Pod에 전용 코어(`cpuset`) 할당.

## 관련 실습

- [cgroups-namespaces/memory-limit](../../labs/cgroups-namespaces/memory-limit/README.md)
