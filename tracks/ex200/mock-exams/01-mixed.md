# EX200 모의 01 (직접 작성, 2시간 목표, RHEL 10)

시작 전: VM 스냅샷. 끝나면 **재부팅 후** 모든 요구사항이 유지되는지 확인.

1. root 비밀번호를 모르는 상태에서 `Lab-Root-2026!`으로 재설정하라. → [lab](../../../labs/boot/root-password-recovery/README.md)
2. 고정 IP 구성: 실습 환경의 IP 계획에 맞게 IPv4/IPv6, 게이트웨이, DNS, 호스트명. → [lab](../../../labs/networking/nmcli-static/README.md)
3. BaseOS/AppStream 로컬(또는 사내) 리포지토리를 `/etc/yum.repos.d/`에 구성하라.
4. Flatpak 원격 저장소를 추가하고 앱 하나를 설치하라.
5. 그룹 `sysops`, 사용자 `alice`(보조 그룹 sysops), `bob`(로그인 셸 없음), `carol`(UID 3001). 모두 비밀번호 `redhat`, `alice`는 90일마다 비밀번호 변경.
6. `sysops` 그룹은 비밀번호 없이 sudo 가능.
7. `/shared/sysops`: 그룹 소유 `sysops`, 그룹원만 읽기/쓰기, 새 파일은 자동으로 `sysops` 그룹.
8. `alice`의 crontab: 평일 14:23에 `logger "mock"` 실행.
9. `chronyd`가 `time.example.lab`을 쓰도록.
10. `vg_mock`(PE 16MiB)에 `lv_mock` 20 extents, XFS, `/mnt/mock`에 UUID로 영구 마운트. 그리고 50MiB 늘려라. → [lab](../../../labs/storage/lvm-extend/README.md)
11. 512MiB swap 파티션 추가, 영구 활성.
12. autofs: `/rhome/<user>`가 NFS `nfs.example.lab:/home/<user>`를 자동 마운트.
13. httpd가 `/srv/web`을 포트 8088로 서비스하도록, SELinux enforcing 유지. → [lab](../../../labs/selinux/httpd-custom-docroot/README.md)
14. `/usr/share` 아래 `alice` 소유 파일을 모두 `/root/alice-files`에 경로째 복사.
15. `/etc` 를 bzip2 아카이브 `/root/etc.tar.bz2`로.
16. 스크립트 `/usr/local/bin/sizeof`: 인자로 받은 각 디렉터리의 용량을 출력, 인자가 없으면 사용법 출력 후 종료 코드 1.
17. 기본 부팅 타깃을 `multi-user.target`으로, 저널을 영구 저장.
18. 권장 tuned 프로파일 적용.
