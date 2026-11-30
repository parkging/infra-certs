# 풀이: account-locked

```bash
su - devuser                 # 비밀번호 입력 → "Authentication failure" 또는 "account has expired"
journalctl -t su -n 5        # 또는 /var/log/secure
#  pam_unix(su-l:account): account devuser has expired (account expired)

passwd -S devuser            # devuser LK ... (Password locked.)
chage -l devuser             # Account expires: <과거 날짜>
getent passwd devuser        # ...:/sbin/nologin
faillock --user devuser      # 실패 횟수 기록

passwd -u devuser            # 또는 usermod -U
chage -E -1 devuser          # 만료 없음
usermod -s /bin/bash devuser
faillock --user devuser --reset
```

## 인증이 실패하는 지점 정리

| 단계 (PAM) | 확인 | 흔한 원인 |
|---|---|---|
| auth | `/var/log/secure`, `faillock` | 비밀번호 틀림, faillock 잠금, 비밀번호 잠금(`!`) |
| account | `chage -l` | 계정 만료(`-E`), 비밀번호 만료 후 비활성(`-I`), `pam_access`/`pam_time` |
| session | 로그인 직후 끊김 | 셸이 nologin, 홈 디렉터리 없음, `pam_limits` |
| password | 비밀번호 변경 시 | `pwquality.conf` 규칙 |

- PAM 설정은 `authselect`가 관리한다. 직접 `/etc/pam.d/system-auth`를 고치기보다 `authselect current`, `authselect enable-feature with-faillock` 등을 쓴다.
- `/etc/security/faillock.conf`: `deny`, `unlock_time`.
