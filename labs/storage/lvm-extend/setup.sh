#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_rhel_like
disk=$(lab_disk)

info "기존 실습 흔적 정리"
swapoff /dev/vg_lab/lv_swap 2>/dev/null || true
umount /lab/app /lab/logs 2>/dev/null || true
sed -i '\|/lab/app\|/lab/logs\|vg_lab-lv_swap\|vg_lab/lv_swap|d' /etc/fstab
vgremove -fy vg_lab >/dev/null 2>&1 || true
wipefs -aq "$disk"

info "GPT 파티션 2GiB → vg_lab (PE 8MiB) → lv_app 300MiB XFS"
parted -s "$disk" mklabel gpt mkpart lab 1MiB 2049MiB set 1 lvm on
udevadm settle
part=$(lsblk -lnpo NAME "$disk" | sed -n 2p)
pvcreate -qy "$part"
vgcreate -q -s 8M vg_lab "$part"
lvcreate -qy -n lv_app -L 300M vg_lab
mkfs.xfs -q /dev/vg_lab/lv_app
mkdir -p /lab/app /lab/logs
echo "/dev/vg_lab/lv_app  /lab/app  xfs  defaults  0 0" >> /etc/fstab
systemctl daemon-reload
mount /lab/app
dd if=/dev/urandom of=/lab/app/data.bin bs=1M count=50 status=none
sha256sum /lab/app/data.bin | awk '{print $1}' > /root/.lab-lvm-sum
info "setup 완료"
