#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: account-locked"
check "비밀번호 잠금 해제 (passwd -S 가 LK 아님)" bash -c '[[ $(passwd -S devuser | awk "{print \$2}") != L* ]]'
check "비밀번호는 Dev-Pass-1 그대로" python3 -W ignore -c '
import crypt, sys
h = next(l.split(":")[1] for l in open("/etc/shadow") if l.startswith("devuser:"))
sys.exit(0 if crypt.crypt("Dev-Pass-1", h) == h else 1)'
check "계정 만료일 없음 또는 미래" bash -c '
  e=$(getent shadow devuser | cut -d: -f8); [[ -z $e ]] || (( e > $(date +%s) / 86400 ))'
check "로그인 셸 /bin/bash" bash -c '[[ $(getent passwd devuser | cut -d: -f7) == /bin/bash ]]'
check "faillock 잠금 없음" bash -c '! faillock --user devuser | grep -qE "^[0-9]{4}-.*V$"'
check "PAM 계정 단계 통과 (runuser)" runuser -u devuser -- true
summary
