# 풀이: collab-dir

```bash
groupadd sysops
useradd -G sysops alice
useradd -G sysops -s /sbin/nologin bob
useradd -u 3001 carol
for u in alice bob carol; do echo 'Lab-Pass-1' | passwd --stdin "$u"; done

chage -M 90 -W 7 alice
chage -l alice

echo '%sysops ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/sysops
chmod 440 /etc/sudoers.d/sysops
visudo -cf /etc/sudoers.d/sysops

mkdir -p /shared/sysops
chgrp sysops /shared/sysops
chmod 3770 /shared/sysops          # 2000 SGID + 1000 sticky + 770

sed -i -E 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS\t60/' /etc/login.defs
```

## 함정

- `usermod -G sysops alice`는 기존 보조 그룹을 **덮어쓴다**. 추가는 `-aG`.
- `/etc/login.defs` 변경은 **이후에 만드는** 사용자에게만 적용. 기존 사용자는 `chage`.
- `passwd --stdin`은 RHEL 전용 옵션. 이식성 있게는 `echo 'u:pw' | chpasswd`.
- sudoers.d 파일명에 `.`이나 `~`가 들어가면 무시된다.
- 숫자 권한 앞자리: 4 = SUID, 2 = SGID, 1 = sticky.
