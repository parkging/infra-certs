# 백로그

아직 채우지 못한 것. 끝난 항목은 지우고, 관련 PR을 링크한다.

## 0. 실습 실기 검증 (최우선)

모든 실습 스크립트는 문법 검사와 CI(shellcheck)만 통과했고 **실제 VM·클러스터에서는 아직 돌려보지 않았다.**
RHEL 10.2 VM과 kubeadm 클러스터에서 `setup → (break) → 풀이 → verify`를 한 번씩 돌리고 아래 표를 채운다.

| 실습 | 검증 환경 | 결과 | 메모 |
|---|---|---|---|
| boot/fstab-typo | | | |
| boot/root-password-recovery | | | rd.break 동작, python `crypt` 모듈 여부 |
| systemd/broken-unit | | | |
| systemd/timer-cron | | | |
| storage/lvm-extend | | | |
| storage/lvm-restore | | | |
| storage/autofs-nfs | | | |
| selinux/httpd-custom-docroot | | | |
| networking/nmcli-static | | | |
| users/collab-dir | | | |
| scripting/sizeof | | | |
| security/account-locked | | | |
| observability/missing-library | | | RHEL 10 AppStream에 jq 있는지 |
| cgroups-namespaces/memory-limit | | | |
| kernel-tuning/tuned-custom-profile | | | 사용자 프로파일 경로 |
| kernel-tuning/sysctl-memory-net | | | |
| k8s/etcd-backup-restore | | | etcdctl/etcdutl 설치 방법 |
| k8s/kubelet-down | | | |
| k8s/apiserver-broken | | | |
| k8s/networkpolicy-default-deny | | | CNI 종류 |
| k8s/rbac-serviceaccount | | | |
| k8s/pv-pvc-static | | | |
| k8s/scheduling-taint-affinity | | | |
| ansible/playbooks/site.yml | | | containerd 2.x 설정 형식 |

## 1. 실습이 아직 없는 출제 항목

### CKA
- [ ] kubeadm 클러스터 설치 (init/join) — 절차 실습 + 검증
- [ ] kubeadm 마이너 버전 업그레이드 (CP → 워커)
- [ ] 고가용성 컨트롤 플레인 (CP 3대, LB)
- [ ] Helm 설치·업그레이드·롤백
- [ ] Kustomize base/overlay
- [ ] Gateway API (GatewayClass, Gateway, HTTPRoute)
- [ ] Ingress
- [ ] CRD 설치, Operator 배포
- [ ] HPA (metrics-server 포함)
- [ ] Deployment 롤아웃·롤백, ConfigMap/Secret 주입, probe, PDB
- [ ] CoreDNS 트러블슈팅
- [ ] Service selector/targetPort 불일치 트러블슈팅
- [ ] 인증서 만료 확인·갱신

### EX200
- [ ] 리포지토리 구성 (로컬 ISO + 원격)
- [ ] Flatpak remote 추가·설치·제거
- [ ] 저널 영구화, 기본 타깃 변경, 부트로더 수정 (grubby)
- [ ] chrony 클라이언트
- [ ] 프로세스 관리 (CPU 과다 프로세스 찾기·종료, renice), tuned 프로파일 선택
- [ ] tar/find 를 이용한 파일 수집·아카이브
- [ ] SSH 키 인증, umask 영구 설정

### EX294
- [ ] 위 RHEL 실습들의 "정답 상태" role: users/collab-dir, storage/lvm-extend, storage/autofs-nfs, systemd/timer-cron, networking/nmcli-static
- [ ] Ansible Vault 예제 (사용자 비밀번호)
- [ ] RHEL System Roles 예제 (timesync, selinux, storage)
- [ ] VS Code dev container 구성 (`.devcontainer/`) + ansible-navigator
- [ ] 모의 문제 해답 플레이북

### EX342
- [ ] LUKS 헤더 손상·복원
- [ ] RPM DB 손상·재구성
- [ ] 네트워크 연결 장애 (라우팅·DNS·방화벽 복합) + tcpdump
- [ ] kdump 구성 + vmcore 확인
- [ ] rsyslog 중앙 로그 수집
- [ ] AIDE 변경 감시
- [ ] Web console(Cockpit)
- [ ] 커널 모듈 블랙리스트/파라미터 문제로 장치가 안 보이는 상황
- [ ] 메모리 누수 앱 (valgrind), strace로 설정 파일 경로 찾기

### EX442
- [ ] PCP 로깅 + 아카이브 분석
- [ ] I/O 스케줄러 영구 설정 (udev 규칙)
- [ ] NUMA 배치 (numactl, systemd NUMAPolicy)
- [ ] eBPF 도구 (bcc-tools, bpftrace), SystemTap
- [ ] 프로세스 우선순위·실시간 정책 (chrt, taskset)
- [ ] UDP 수신 드롭 재현과 버퍼 조정
- [ ] dirty page writeback 효과 측정 (fio)

## 2. 문서

- [ ] `concepts/` 각 문서에 그림(다이어그램) 보강
- [ ] 모의 문제 해답 (실습과 연결된 것 외)
- [ ] `journal/` 실제 학습 로그 시작

## 3. 리포 운영

- [ ] LICENSE 결정 (예: 문서 CC BY-SA 4.0, 코드 MIT)
- [ ] 실습 검증 결과를 기록할 형식 (위 표를 실습 README 상단 배지로 옮길지)
