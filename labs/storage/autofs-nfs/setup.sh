#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_rhel_like
dnf -y -q install nfs-utils autofs >/dev/null
mkdir -p /srv/nfs/home/u1 /srv/nfs/home/u2 /srv/nfs/share
echo u1 > /srv/nfs/home/u1/whoami; echo u2 > /srv/nfs/home/u2/whoami; echo share > /srv/nfs/share/hello
chmod 777 /srv/nfs/home/u1 /srv/nfs/home/u2
cat > /etc/exports.d/lab.exports <<'X'
/srv/nfs/home  localhost(rw,no_root_squash)
/srv/nfs/share localhost(rw)
X
systemctl enable -q --now nfs-server
exportfs -ra
# 이전 실습 흔적 정리
systemctl stop autofs 2>/dev/null || true
rm -f /etc/auto.master.d/lab*.autofs /etc/auto.lab* /etc/auto.rhome
umount /mnt/nfs-share 2>/dev/null || true
sed -i '\|/mnt/nfs-share|d' /etc/fstab
systemctl daemon-reload
info "setup 완료. export 목록:"; showmount -e localhost
