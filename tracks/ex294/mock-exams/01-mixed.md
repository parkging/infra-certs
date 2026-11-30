# EX294 모의 01 (직접 작성, 3시간 목표)

환경: control 1 + managed 3 (`dev`, `test`, `prod` 그룹). 모든 작업은 `/home/ansible/mock` 에서, Git 리포로 관리.

1. `ansible.cfg`, `ansible-navigator.yml`, 정적 inventory 작성. `webservers` 그룹은 `dev`+`test`의 자식 그룹.
2. ad-hoc 스크립트 `adhoc.sh`: 모든 노드에 BaseOS/AppStream 리포 구성.
3. `packages.yml`: `dev`에 `php`,`mariadb` 설치, `prod`에 `RPM Development Tools` 그룹 설치, 모든 노드 업데이트.
4. `roles/apache`: httpd 설치·기동, 방화벽 허용, 템플릿으로 `index.html`에 FQDN과 IP 출력. `apache.yml`로 `webservers`에 적용.
5. Galaxy `requirements.yml`로 role 하나와 collection 하나를 설치하고 사용.
6. RHEL System Role `timesync`로 모든 노드 NTP 구성.
7. `lv.yml`: `research` VG가 있으면 1500MiB LV, 공간 부족이면 800MiB로 만들고 메시지 출력, VG가 없으면 메시지만 (block/rescue, when).
8. `hosts.j2` 템플릿으로 모든 노드의 `/etc/myhosts` 생성 (`dev` 그룹에만).
9. `users.yml`: vault로 암호화된 `secret.yml`의 비밀번호로 사용자 생성. 개발자는 `dev`·`test`, 매니저는 `prod`.
10. `cron.yml`: `natasha` 사용자로 2분마다 `logger` 실행.
11. `selinux.yml`: 모든 노드 enforcing, `httpd_can_network_connect` on 영구.
12. VS Code dev container에서 `apache.yml`을 실행하고 결과를 Git에 커밋·푸시.
