#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: fstab-typo"
check "실패한 unit 없음" bash -c '[[ -z $(systemctl list-units --state=failed --no-legend) ]]'
check "fstab 검증 통과" findmnt --verify
check "/data 가 UUID= 로 등록" grep -qE '^UUID=[^ ]+[[:space:]]+/data[[:space:]]+xfs' /etc/fstab
check "fstab UUID 가 실제 장치와 일치" bash -c '
  u=$(awk "\$2==\"/data\"{print \$1}" /etc/fstab | cut -d= -f2)
  [[ -n $u && -e /dev/disk/by-uuid/$u ]]'
check "/data 마운트됨" mountpoint -q /data
check "/data/lab-ok 존재" test -e /data/lab-ok
summary
