#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_rhel_like
disk=$(lab_disk)
umount /lab/db 2>/dev/null || true
sed -i '\|/lab/db|d' /etc/fstab
vgremove -fy vg_rescue >/dev/null 2>&1 || true
wipefs -aq "$disk"
lvmconfig devices/issue_discards 2>/dev/null | grep -q '=1' && die "issue_discards=1 이면 이 실습은 불가능합니다"
pvcreate -qy "$disk"
vgcreate -q vg_rescue "$disk"
lvcreate -qy -n lv_scratch -L 100M vg_rescue
lvcreate -qy -n lv_db -L 400M vg_rescue
mkfs.xfs -q /dev/vg_rescue/lv_db
mkdir -p /lab/db
mount /dev/vg_rescue/lv_db /lab/db
for i in $(seq 1 20); do head -c 1M /dev/urandom > /lab/db/table$i.dat; done
(cd /lab/db && sha256sum *.dat) > /root/.lab-lvmr-sums
info "setup 완료"
