# EX342 출제 범위 — Red Hat Certified Advanced System Administrator in Enterprise Linux

> 기준: **RHEL 10.2** (공식 페이지 "based on Red Hat Enterprise Linux version 10.2"). 시험 시간 4시간. 확인일: 2026-11-30
> 공식 페이지에 "Multiple versions of this exam are in use"라고 되어 있으니 응시 예약 시 버전 확인.
> 원문: https://www.redhat.com/en/services/training/ex342-red-hat-certified-specialist-linux-diagnostics-and-troubleshooting
> 예전 이름: Red Hat Certified Specialist in Linux Diagnostics and Troubleshooting

## 일반적인 트러블슈팅 방법 → [observability](../../concepts/observability/README.md)
- [ ] 문서 참조 (man, /usr/share/doc, 지식베이스)
- [ ] 시스템 핵심 지표 모니터링
- [ ] RHEL Web console(Cockpit)로 모니터링
- [ ] Ansible로 시스템 구성
- [ ] 로그를 중앙 호스트로 전송 (rsyslog)
- [ ] AIDE로 파일·디렉터리 변경 감시

## 시스템 시작 문제 → [boot](../../concepts/boot/README.md), [systemd](../../concepts/systemd/README.md)
- [ ] 부팅을 막는 서비스 실패 진단·해결
  - 실습: [labs/systemd/broken-unit](../../labs/systemd/broken-unit/README.md)
- [ ] root 제어권 되찾기
  - 실습: [labs/boot/root-password-recovery](../../labs/boot/root-password-recovery/README.md)
- [ ] 부팅 문제 진단·해결 (GRUB2, initramfs, fstab)
  - 실습: [labs/boot/fstab-typo](../../labs/boot/fstab-typo/README.md)
- [ ] 하드웨어 문제 식별
- [ ] 커널 모듈과 파라미터 관리

## 파일시스템 문제 → [storage](../../concepts/storage/README.md)
- [ ] 손상된 파일시스템 복구 (xfs_repair, fsck)
- [ ] 깨진 LVM 구성 복구 (메타데이터 백업·복원)
  - 실습: [labs/storage/lvm-restore](../../labs/storage/lvm-restore/README.md)
- [ ] 암호화된 파일시스템(LUKS)의 데이터 복구

## 패키지 관리 문제
- [ ] 의존성 문제 해결
- [ ] 손상된 RPM 데이터베이스 복구
- [ ] 변경된 파일 식별·보고 (rpm -V)
  - 개념: [concepts/packages](../../concepts/packages/README.md)

## 네트워크 연결 문제 → [networking](../../concepts/networking/README.md)
- [ ] 연결성 확인
- [ ] 연결 문제 식별·수정
- [ ] 네트워크 트래픽 검사 (tcpdump 등)

## 애플리케이션 문제
- [ ] 라이브러리 의존성 (ldd)
  - 실습: [labs/observability/missing-library](../../labs/observability/missing-library/README.md)
- [ ] 메모리 누수 식별 (valgrind 등)
- [ ] 표준 디버깅 도구 (strace, ltrace, gdb)
- [ ] SELinux 문제 진단 → [selinux](../../concepts/selinux/README.md)
  - 실습: [labs/selinux/httpd-custom-docroot](../../labs/selinux/httpd-custom-docroot/README.md)

## 인증 문제
- [ ] PAM 문제 해결
- [ ] 로컬 사용자 계정 정책 문제
  - 개념: [concepts/users-permissions](../../concepts/users-permissions/README.md)
  - 실습: [labs/security/account-locked](../../labs/security/account-locked/README.md)

## 외부 분석을 위한 정보 수집
- [ ] 커널 크래시 덤프 수집 (kdump)
- [ ] 시스템 정보 수집 (sos report)

## K8s 노드에서는
- kubelet이 안 뜨는 노드, CNI 장애, 노드 디스크 압박, containerd 문제를 위 방법론으로 접근
