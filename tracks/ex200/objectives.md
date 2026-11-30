# EX200 (RHCSA) 출제 범위

> 기준: **RHEL 10** (공식 페이지 "This exam is based on Red Hat Enterprise Linux 10"). 확인일: 2026-11-30
> 원문: https://www.redhat.com/en/services/training/ex200-red-hat-certified-system-administrator-rhcsa-exam
> 아래 항목은 공식 Study points 63개를 한국어로 옮긴 것. 정확한 문구는 원문 확인.

## 필수 도구 이해·사용 (Understand and use essential tools)
- [ ] 셸 프롬프트에서 올바른 문법으로 명령 실행
- [ ] 입출력 리다이렉션 (>, >>, |, 2> 등)
- [ ] grep과 정규식으로 텍스트 분석
- [ ] SSH로 원격 시스템 접속
- [ ] 멀티유저 타깃에서 로그인, 사용자 전환
- [ ] tar, star, gzip, bzip2로 압축·해제
- [ ] 텍스트 파일 생성·편집
- [ ] 파일·디렉터리 생성, 삭제, 복사, 이동
- [ ] 하드 링크, 심볼릭 링크 생성
- [ ] ugo/rwx 권한 조회·설정·변경
- [ ] man, info, /usr/share/doc 문서 찾기

## 소프트웨어 관리 (Manage software)
- [ ] RPM 리포지토리 구성
- [ ] RPM 패키지 설치·제거
- [ ] Flatpak 리포지토리 구성
- [ ] Flatpak 패키지 설치·제거
  - 개념: [concepts/packages](../../concepts/packages/README.md)

## 간단한 셸 스크립트 (Create simple shell scripts)
- [ ] 조건 실행 (if, test, [], 등)
- [ ] 파일 목록 처리 등 반복문
- [ ] 위치 인자 처리 ($1, $2 ...)
- [ ] 셸 명령 출력을 스크립트 안에서 처리
  - 개념: [concepts/shell-scripting](../../concepts/shell-scripting/README.md)
  - 실습: [labs/scripting/sizeof](../../labs/scripting/sizeof/README.md)

## 실행 중인 시스템 운영 (Operate running systems) → [boot](../../concepts/boot/README.md), [systemd](../../concepts/systemd/README.md)
- [ ] 정상 부팅, 재부팅, 종료
- [ ] 수동으로 다른 타깃으로 부팅
- [ ] 부팅 과정에 개입해 시스템 접근 획득 (root 비밀번호 복구)
  - 실습: [labs/boot/root-password-recovery](../../labs/boot/root-password-recovery/README.md)
- [ ] CPU·메모리 과다 사용 프로세스 식별·종료
- [ ] 프로세스 스케줄링 조정 (nice/renice)
- [ ] tuned 프로파일 관리
- [ ] 시스템 로그·저널 위치 파악과 해석
- [ ] 시스템 저널 영구 보존
- [ ] 네트워크 서비스 시작·중지·상태 확인
- [ ] 시스템 간 안전한 파일 전송

## 로컬 스토리지 구성 (Configure local storage) → [storage](../../concepts/storage/README.md)
- [ ] GPT 디스크 파티션 조회·생성·삭제
- [ ] PV 생성·제거
- [ ] PV를 VG에 할당
- [ ] LV 생성·삭제
- [ ] UUID 또는 라벨로 부팅 시 마운트 구성
  - 실습: [labs/boot/fstab-typo](../../labs/boot/fstab-typo/README.md)
- [ ] 기존 데이터 손상 없이 파티션·LV·swap 추가
  - 실습: [labs/storage/lvm-extend](../../labs/storage/lvm-extend/README.md)

## 파일시스템 생성·구성 (Create and configure file systems)
- [ ] VFAT, ext4, XFS 생성·마운트·해제·사용
- [ ] NFS 마운트·해제
- [ ] autofs 구성
  - 실습: [labs/storage/autofs-nfs](../../labs/storage/autofs-nfs/README.md)
- [ ] 기존 LV 확장
- [ ] 파일 권한 문제 진단·수정

## 시스템 배포·구성·유지보수 (Deploy, configure, and maintain systems)
- [ ] at, cron, systemd timer로 작업 예약
  - 실습: [labs/systemd/timer-cron](../../labs/systemd/timer-cron/README.md)
- [ ] 서비스 시작·중지, 부팅 시 자동 시작 설정
  - 실습: [labs/systemd/broken-unit](../../labs/systemd/broken-unit/README.md)
- [ ] 특정 타깃으로 자동 부팅 설정
- [ ] 시간 동기화 클라이언트 구성 (chronyd)
- [ ] CDN·원격·로컬 리포지토리에서 패키지 설치·업데이트
- [ ] 부트로더 수정

## 기본 네트워킹 (Manage basic networking) → [networking](../../concepts/networking/README.md)
- [ ] IPv4, IPv6 주소 구성
  - 실습: [labs/networking/nmcli-static](../../labs/networking/nmcli-static/README.md)
- [ ] 호스트명 해석 구성
- [ ] 부팅 시 네트워크 서비스 자동 시작
- [ ] firewalld / firewall-cmd로 접근 제한

## 사용자·그룹 (Manage users and groups)
- [ ] 로컬 사용자 생성·삭제·수정
- [ ] 비밀번호 변경, 비밀번호 만료 정책 조정
- [ ] 로컬 그룹과 멤버십 관리
- [ ] 특권 접근(sudo) 구성
  - 개념: [concepts/users-permissions](../../concepts/users-permissions/README.md)
  - 실습: [labs/users/collab-dir](../../labs/users/collab-dir/README.md)

## 보안 (Manage security) → [selinux](../../concepts/selinux/README.md)
- [ ] firewalld 방화벽 구성
- [ ] 기본 파일 권한(umask) 관리
- [ ] SSH 키 기반 인증 구성
- [ ] SELinux enforcing/permissive 설정
- [ ] 파일·프로세스 SELinux 컨텍스트 확인
- [ ] 기본 파일 컨텍스트 복원
- [ ] SELinux 포트 라벨 관리
- [ ] SELinux boolean 사용
  - 실습: [labs/selinux/httpd-custom-docroot](../../labs/selinux/httpd-custom-docroot/README.md)

> 현행 목록에는 컨테이너(Podman) 섹션이 없고 Flatpak 관리가 들어 있다. 예전 RHEL 9 기준 자료로 공부할 때 주의.
