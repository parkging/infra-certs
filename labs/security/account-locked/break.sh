#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
passwd -l devuser >/dev/null                 # 비밀번호 해시 앞에 ! → 잠금
chage -E "$(date -d '-3 days' +%F)" devuser   # 계정 만료
usermod -s /sbin/nologin devuser             # 셸 없음
info "장애가 주입됐습니다. README의 증상을 보고 해결하세요."
