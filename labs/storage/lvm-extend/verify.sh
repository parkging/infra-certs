#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: lvm-extend"

check "lv_app 760~840 MiB" bash -c "s=\$(lvs --noheadings --units m --nosuffix -o lv_size vg_lab/lv_app | awk '{printf \"%d\", \$1}'); (( s>=760 && s<=840 ))"
check "/lab/app 파일시스템도 750 MiB 이상" bash -c '(( $(df -m --output=size /lab/app | tail -1) >= 750 ))'
check "data.bin 무결성" bash -c '[[ $(sha256sum /lab/app/data.bin | cut -d" " -f1) == $(cat /root/.lab-lvm-sum) ]]'
check "lv_swap 약 256 MiB" bash -c "s=\$(lvs --noheadings --units m --nosuffix -o lv_size vg_lab/lv_swap | awk '{printf \"%d\", \$1}'); (( s>=248 && s<=264 ))"
check "lv_swap 활성" bash -c 'swapon --show=NAME --noheadings | xargs -r -n1 readlink -f | grep -qx "$(readlink -f /dev/vg_lab/lv_swap)"'
check "lv_swap fstab 등록" bash -c 'grep -Eq "^[^#]*(vg_lab-lv_swap|vg_lab/lv_swap|UUID=$(blkid -s UUID -o value /dev/vg_lab/lv_swap))[[:space:]]+(none|swap)[[:space:]]+swap" /etc/fstab'
check "lv_logs 가 25 extents" bash -c '[[ $(lvs --noheadings -o seg_size_pe vg_lab/lv_logs | tr -d " ") == 25 ]]'
check "lv_logs 가 ext4" bash -c '[[ $(blkid -s TYPE -o value /dev/vg_lab/lv_logs) == ext4 ]]'
check "/lab/logs UUID로 fstab 등록" bash -c 'grep -Eq "^UUID=$(blkid -s UUID -o value /dev/vg_lab/lv_logs)[[:space:]]+/lab/logs[[:space:]]+ext4" /etc/fstab'
check "/lab/logs 마운트됨" mountpoint -q /lab/logs
check "fstab 검증 통과" findmnt --verify
summary
