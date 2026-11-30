# Labs

## 실습 흐름

```bash
sudo ./setup.sh     # 1. 환경 준비 (패키지, 서비스 등). 정상 상태를 만든다
sudo ./break.sh     # 2. 장애 주입 (트러블슈팅 실습만). 무엇을 망가뜨렸는지 출력하지 않는다
#                     3. README의 증상만 보고 직접 진단·복구
sudo ./verify.sh    # 4. 채점. 전부 PASS면 exit 0
#                     5. 막혔거나 끝났으면 solution.md 확인
```

`break.sh`가 없는 실습은 "구성 실습"이다. README의 요구사항대로 직접 구성한 뒤 `verify.sh`로 채점한다.

## 규칙

- 스크립트는 멱등하게. 여러 번 돌려도 같은 결과가 나와야 반복 연습이 된다.
- 공통 함수는 `_lib/common.sh`를 source해서 쓴다.
- 대상 OS는 README 상단에 명시 (예: RHEL 10 계열 / kubeadm 클러스터).
- 새 실습: `scripts/new-lab.sh <주제> <이름>`

## 실습 목록

| 주제 | 실습 | 종류 | 대상 | 관련 시험 |
|---|---|---|---|---|
| boot | [fstab-typo](boot/fstab-typo/README.md) | 트러블슈팅 (재부팅) | RHEL VM + 디스크 | EX200, EX342 |
| boot | [root-password-recovery](boot/root-password-recovery/README.md) | 트러블슈팅 (콘솔) | RHEL VM | EX200, EX342 |
| systemd | [broken-unit](systemd/broken-unit/README.md) | 트러블슈팅 | RHEL VM | EX200, EX342 |
| storage | [lvm-extend](storage/lvm-extend/README.md) | 구성 | RHEL VM + 디스크 | EX200 |
| selinux | [httpd-custom-docroot](selinux/httpd-custom-docroot/README.md) | 트러블슈팅 | RHEL VM | EX200, EX342 |
| networking | [nmcli-static](networking/nmcli-static/README.md) | 구성 | RHEL VM | EX200 |
| observability | [missing-library](observability/missing-library/README.md) | 트러블슈팅 | RHEL VM | EX342 |
| cgroups-namespaces | [memory-limit](cgroups-namespaces/memory-limit/README.md) | 구성 | RHEL VM | EX442 |
| kernel-tuning | [tuned-custom-profile](kernel-tuning/tuned-custom-profile/README.md) | 구성 | RHEL VM | EX442 |
| k8s | [etcd-backup-restore](k8s/etcd-backup-restore/README.md) | 구성 + 복구 | control-plane 노드 | CKA |
| k8s | [kubelet-down](k8s/kubelet-down/README.md) | 트러블슈팅 | worker 노드 | CKA |
| k8s | [networkpolicy-default-deny](k8s/networkpolicy-default-deny/README.md) | 구성 | kubectl | CKA |
| users | [collab-dir](users/collab-dir/README.md) | 구성 | RHEL VM | EX200 |
| scripting | [sizeof](scripting/sizeof/README.md) | 구성 | RHEL VM | EX200 |
| storage | [autofs-nfs](storage/autofs-nfs/README.md) | 구성 | RHEL VM | EX200 |
| systemd | [timer-cron](systemd/timer-cron/README.md) | 구성 | RHEL VM | EX200 |
| storage | [lvm-restore](storage/lvm-restore/README.md) | 트러블슈팅 | RHEL VM + 디스크 | EX342 |
| security | [account-locked](security/account-locked/README.md) | 트러블슈팅 | RHEL VM | EX342, EX200 |
| kernel-tuning | [sysctl-memory-net](kernel-tuning/sysctl-memory-net/README.md) | 구성 | RHEL VM | EX442 |
| k8s | [rbac-serviceaccount](k8s/rbac-serviceaccount/README.md) | 구성 | kubectl | CKA |
| k8s | [apiserver-broken](k8s/apiserver-broken/README.md) | 트러블슈팅 | control-plane 노드 | CKA |
| k8s | [pv-pvc-static](k8s/pv-pvc-static/README.md) | 구성 | kubectl | CKA |
| k8s | [scheduling-taint-affinity](k8s/scheduling-taint-affinity/README.md) | 구성 | kubectl, 워커 2+ | CKA |

"디스크"가 붙은 실습은 비어 있는 추가 디스크가 필요하다. `LAB_DISK=/dev/vdX` 로 지정 (기본 `/dev/vdb`). **그 디스크의 데이터는 지워진다.**
