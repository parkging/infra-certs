#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: lvm-restore"
check "lv_db 존재·활성" bash -c '[[ $(lvs --noheadings -o lv_active vg_rescue/lv_db | xargs) == active ]]'
check "/lab/db 마운트" mountpoint -q /lab/db
check "데이터 20개 파일 무결성" bash -c 'cd /lab/db && sha256sum -c --quiet /root/.lab-lvmr-sums'
summary
