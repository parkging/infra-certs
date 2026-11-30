# 풀이: root-password-recovery

## 복구

1. 재부팅 → GRUB 메뉴에서 기본 엔트리에 `e`
2. `linux` 줄 끝에 `rd.break` 추가 → `Ctrl+x`
3. initramfs 셸에서:

```bash
mount -o remount,rw /sysroot
chroot /sysroot
passwd root                           # Lab-Root-2026!
rm /etc/sudoers.d/zz-lab-deny
touch /.autorelabel
exit
exit                                  # 부팅 계속 → 자동 relabel 후 한 번 더 재부팅
```

`rd.break`가 막힌 환경이라면 `init=/bin/bash`:

```bash
mount -o remount,rw /
passwd root
rm /etc/sudoers.d/zz-lab-deny
touch /.autorelabel
exec /sbin/init                       # 또는 /usr/sbin/reboot -f
```

## 왜 /.autorelabel 인가

rd.break 시점에는 SELinux 정책이 로드되지 않았다. 그 상태에서 `passwd`가 새로 쓴 `/etc/shadow`는 라벨이 없거나 틀려서(`unlabeled_t`), 다음 부팅 때 로그인 프로세스가 읽지 못한다.

대안: relabel 대신 부팅 후 `restorecon -v /etc/shadow` (root로 로그인할 수 있다면 — 보통은 못 하므로 autorelabel이 안전).

## 배운 점

- GRUB 비밀번호(`grub2-setpassword`)를 걸면 이 경로를 막을 수 있다. 콘솔 접근 = root 권한이라는 점.
