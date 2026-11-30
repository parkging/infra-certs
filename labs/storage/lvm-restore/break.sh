#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
umount /lab/db
lvremove -qy vg_rescue/lv_db >/dev/null
lvremove -qy vg_rescue/lv_scratch >/dev/null      # 같이 지워짐 (이건 복구하지 않아도 됨)
info "장애가 주입됐습니다. README의 증상을 보고 해결하세요."
