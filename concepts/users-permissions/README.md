# 사용자·그룹·권한 (계정 DB, 권한 비트, ACL, sudo, PAM)

## 핵심 모델

```
로그인 요청
  └─ PAM (/etc/pam.d/*)  auth → account → password → session
       ├─ /etc/passwd   사용자명:x:UID:GID:GECOS:홈:셸
       ├─ /etc/shadow   사용자명:해시:마지막변경:최소:최대:경고:비활성:만료일:
       ├─ /etc/group    그룹명:x:GID:보조멤버,...
       └─ /etc/gshadow
  → 프로세스의 자격 (UID, GID, 보조 그룹)
       └─ 파일 접근: ① DAC (소유자/그룹/기타 rwx + ACL)  ② SELinux
```

- 파일 접근 검사는 **소유자 → 그룹 → 기타** 중 **처음 일치하는 하나만** 본다. 소유자가 `r--`이면 그룹에 `rw-`가 있어도 소유자는 쓸 수 없다.
- 디렉터리의 `r`=목록, `w`=안에 파일 생성·삭제, `x`=진입·통과. 파일 삭제 권한은 **파일이 아니라 디렉터리**의 `w`에서 나온다.

### 특수 비트

| 비트 | 숫자 | 파일 | 디렉터리 |
|---|---|---|---|
| SUID | 4000 | 소유자 권한으로 실행 (`/usr/bin/passwd`) | (의미 없음) |
| SGID | 2000 | 그룹 권한으로 실행 | 새 파일이 **디렉터리 그룹**을 상속 → 협업 디렉터리 |
| sticky | 1000 | | 소유자(와 root)만 삭제 가능 (`/tmp`) |

### umask

새 파일 권한 = 기본(파일 666, 디렉터리 777) − umask. `umask 027` → 파일 640, 디렉터리 750.
영구 설정: 사용자별 `~/.bashrc`, 전체 `/etc/profile.d/*.sh`, 로그인 기본값 `/etc/login.defs`의 `UMASK`.

## 주요 명령·파일

| 목적 | 명령 |
|---|---|
| 사용자 생성 | `useradd -u 3001 -g grp -G g1,g2 -s /bin/bash -d /home/x -c "GECOS" x` |
| 수정 | `usermod -aG wheel x` (`-a` 없으면 보조 그룹 덮어씀), `usermod -L/-U`, `usermod -s /sbin/nologin x` |
| 삭제 | `userdel -r x` (홈까지) |
| 비밀번호 | `passwd x`, `echo pw \| passwd --stdin x`, `echo 'x:pw' \| chpasswd` |
| 만료 정책 | `chage -M 90 -m 1 -W 7 -I 5 -E 2027-12-31 x`, `chage -d 0 x` (다음 로그인 시 변경 강제), `chage -l x` |
| 신규 사용자 기본값 | `/etc/login.defs` (`PASS_MAX_DAYS`, `UID_MIN`, `UMASK`), `/etc/default/useradd`, `/etc/skel/` |
| 그룹 | `groupadd -g 5000 g`, `gpasswd -a x g`, `gpasswd -d x g` |
| 조회 | `id x`, `getent passwd x`, `getent group g`, `groups x` |
| 권한 | `chmod 2770 d`, `chmod u+s,g+s,o+t`, `chown -R u:g d`, `chgrp g f` |
| ACL | `setfacl -m u:x:rw f`, `setfacl -m d:g:dev:rwx d` (기본 ACL = 새 파일에 상속), `getfacl f`, `setfacl -b f` |
| sudo | `/etc/sudoers.d/<name>` + `visudo -cf`, `sudo -l -U x` |
| 비밀번호 품질 | `/etc/security/pwquality.conf` (`minlen`, `dcredit` ...) |
| 로그인 실패 잠금 | `/etc/security/faillock.conf`, `faillock --user x [--reset]` |
| PAM 프로파일 | `authselect current`, `authselect enable-feature with-faillock` |

### sudoers 문법

```
# 누가   어느호스트=(누구로)   무엇을
%sysops  ALL=(ALL)            NOPASSWD: ALL
alice    ALL=(root)           /usr/bin/systemctl restart httpd
Cmnd_Alias NET = /usr/bin/nmcli, /usr/bin/firewall-cmd
%netadm  ALL=(ALL)            NET
```

## 자주 망가지는 지점과 복구 (EX342)

| 증상 | 확인 | 원인 |
|---|---|---|
| 비밀번호가 맞는데 로그인 실패 | `/var/log/secure`, `journalctl -t sshd -t su` | 잠금(`passwd -S`가 LK), faillock, 계정 만료(`chage -l`) |
| 로그인 직후 끊김 | `getent passwd` | 셸이 `nologin`/존재하지 않는 경로, 홈 디렉터리 없음 |
| `sudo: ... is not in the sudoers file` | `sudo -l -U x` | 그룹 누락(재로그인 필요), sudoers.d 파일명에 `.` |
| sudoers 문법 오류로 sudo 전체 불가 | `pkexec visudo` 또는 root 로그인 | 편집은 항상 `visudo` |
| 협업 디렉터리에 만든 파일을 동료가 못 고침 | `ls -l`, `umask` | SGID 없음, umask 022 → 그룹 쓰기 없음 → 기본 ACL이나 umask 조정 |
| `Permission denied`인데 rwx가 맞아 보임 | `ls -Z`, `getfacl`, 상위 디렉터리 `x` | SELinux, ACL mask, 경로 중간 디렉터리 권한 |

`namei -l /path/to/file` 은 경로의 모든 단계 권한을 한 번에 보여준다.

## K8s 노드에서는

- 컨테이너 프로세스의 UID는 Pod `securityContext.runAsUser`/`runAsGroup`/`fsGroup`으로 정해진다. 볼륨 파일 권한 문제는 이 값과 노드 파일 소유권의 관계다.
- `fsGroup`은 볼륨 마운트 시 그룹 소유권을 바꾸고 SGID를 붙인다 — 위의 협업 디렉터리와 같은 원리.
- kubelet·containerd는 root로 동작한다. 노드에 접근할 수 있는 사람이 사실상 클러스터 root다.

## 관련 실습

- [users/collab-dir](../../labs/users/collab-dir/README.md)
- [security/account-locked](../../labs/security/account-locked/README.md)
