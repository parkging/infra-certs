# EX200 치트시트 (RHEL 10)

| 목적 | 명령 | 비고 |
|---|---|---|
| 도움말 | `man -k <키워드>`, `man 5 fstab`, `/usr/share/doc/` | `mandb` 먼저 |
| 리포지토리 추가 | `dnf config-manager --add-repo <url>` 또는 `/etc/yum.repos.d/x.repo` | `gpgcheck`, `enabled=1` |
| 패키지 | `dnf install/remove/provides/history` | |
| Flatpak | `flatpak remote-add --if-not-exists <name> <url>`, `flatpak install <remote> <app>`, `flatpak list`, `flatpak uninstall` | |
| 아카이브 | `tar -czf a.tgz dir`, `-cjf`(bzip2), `-xf`, `-tf` | |
| 찾기 | `find / -user u -type f -exec cp --parents {} /dst \;`, `grep -E` | |
| 권한 | `chmod 2770 dir` (SGID), `chmod o+t`, `umask 027`, `setfacl -m u:x:rw f` | umask 영구: `~/.bashrc`, `/etc/profile.d/` |
| 사용자 | `useradd -u 2000 -G wheel -s /bin/bash u`, `usermod -aG g u`, `chage -M 90 -W 7 u`, `/etc/login.defs` | |
| sudo | `/etc/sudoers.d/x`: `%admins ALL=(ALL) NOPASSWD: ALL`, `visudo -cf` | |
| 프로세스 | `ps aux --sort=-%cpu \| head`, `kill`, `renice -n 5 -p` | |
| tuned | `tuned-adm recommend/profile/active` | |
| 저널 영구화 | `mkdir /var/log/journal`; `journald.conf` `Storage=persistent` | |
| 시간 | `/etc/chrony.conf` `server x iburst`, `chronyc sources -v`, `timedatectl` | |
| 예약 | `crontab -e -u u`, `at now + 5 min`, systemd timer | |
| 기본 타깃 | `systemctl set-default multi-user.target` | |
| 부트 인자 | `grubby --update-kernel=ALL --args=...` | |
| 네트워크 | `nmcli con mod`, `hostnamectl`, `/etc/hosts` | [lab](../../labs/networking/nmcli-static/README.md) |
| 방화벽 | `firewall-cmd --permanent --add-service=x; --reload` | |
| SSH 키 | `ssh-keygen`, `ssh-copy-id u@h` | |
| SELinux | `semanage fcontext/port`, `restorecon -Rv`, `setsebool -P` | [concepts](../../concepts/selinux/README.md) |
| 스토리지 | `parted`, `pvcreate/vgcreate/lvcreate`, `lvextend -r`, `mkswap`, `blkid` | [concepts](../../concepts/storage/README.md) |
| NFS/autofs | `mount -t nfs`, `/etc/auto.master.d/*.autofs` | |
