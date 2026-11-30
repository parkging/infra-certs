# EX342 모의 01 (직접 작성, 4시간 목표, RHEL 10.2)

`labs/`의 트러블슈팅 실습을 무작위 순서로, 해답을 보지 않고 연속 수행한다. 각 실습 뒤 `verify.sh`.

1. [boot/fstab-typo](../../../labs/boot/fstab-typo/README.md)
2. [systemd/broken-unit](../../../labs/systemd/broken-unit/README.md)
3. [selinux/httpd-custom-docroot](../../../labs/selinux/httpd-custom-docroot/README.md)
4. [observability/missing-library](../../../labs/observability/missing-library/README.md)
5. [boot/root-password-recovery](../../../labs/boot/root-password-recovery/README.md)

추가 과제 (verify 없음, 직접 확인):

6. 모든 노드의 로그를 한 노드(`logsrv`)의 rsyslog로 TCP 전송.
7. AIDE로 `/etc` 변경을 감시하고 일부러 파일을 바꿔 탐지되는지 확인.
8. kdump를 구성하고 테스트 크래시를 일으켜 `/var/crash`에 vmcore가 생기는지 확인.
9. 한 사용자가 비밀번호를 5번 틀려 잠겼다. 해제하고 정책(`faillock`)을 확인.
10. LUKS 볼륨의 헤더를 백업한 뒤 헤더를 망가뜨리고 복원.
