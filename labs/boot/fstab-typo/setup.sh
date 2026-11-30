#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_rhel_like
disk=$(lab_disk)

info "$disk 를 XFS로 포맷하고 /data 에 등록"
grep -q ' /data ' /etc/fstab && sed -i '\| /data |d' /etc/fstab
umount /data 2>/dev/null || true
wipefs -aq "$disk"
mkfs.xfs -fq -L labdata "$disk"
mkdir -p /data
uuid=$(blkid -s UUID -o value "$disk")
cp -a /etc/fstab /root/fstab.lab-backup
echo "UUID=$uuid  /data  xfs  defaults  0 0" >> /etc/fstab
systemctl daemon-reload
mount /data && touch /data/lab-ok
info "setup 완료. (원본 fstab 백업: /root/fstab.lab-backup — 정말 막혔을 때만)"
