#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: autofs-nfs"
check "autofs 실행 중" systemctl is-active -q autofs
check "autofs enabled" systemctl is-enabled -q autofs
check "/rhome 은 fstab 에 없음" bash -c '! grep -q "/rhome" /etc/fstab'
check "/rhome/u1 자동 마운트 + 내용" bash -c '[[ $(cat /rhome/u1/whoami) == u1 ]]'
check "/rhome/u2 자동 마운트 + 내용" bash -c '[[ $(cat /rhome/u2/whoami) == u2 ]]'
check "/rhome/u1 이 NFS" bash -c '[[ $(findmnt -no FSTYPE /rhome/u1) == nfs* ]]'
check "/rhome/u1 쓰기 가능" bash -c 'f=/rhome/u1/.w$$; touch "$f" && rm -f "$f"'
check "/mnt/nfs-share fstab 등록 (_netdev)" bash -c 'grep -Eq "^localhost:/srv/nfs/share[[:space:]]+/mnt/nfs-share[[:space:]]+nfs4?[[:space:]]+[^[:space:]]*_netdev" /etc/fstab'
check "/mnt/nfs-share 마운트됨" bash -c 'mountpoint -q /mnt/nfs-share && [[ $(cat /mnt/nfs-share/hello) == share ]]'
check "fstab 검증" findmnt --verify
summary
