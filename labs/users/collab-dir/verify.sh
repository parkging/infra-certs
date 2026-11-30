#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: collab-dir"
pw_ok() { python3 -W ignore -c '
import crypt, sys
u = sys.argv[1]
h = next(l.split(":")[1] for l in open("/etc/shadow") if l.split(":")[0] == u)
sys.exit(0 if crypt.crypt("Lab-Pass-1", h) == h else 1)' "$1"; }
export -f pw_ok
check "그룹 sysops" getent group sysops
check "alice ∈ sysops" bash -c 'id -nG alice | grep -qw sysops'
check "bob ∈ sysops" bash -c 'id -nG bob | grep -qw sysops'
check "bob 로그인 셸 nologin" bash -c '[[ $(getent passwd bob | cut -d: -f7) == */nologin ]]'
check "carol UID 3001" bash -c '[[ $(id -u carol) == 3001 ]]'
check "carol ∉ sysops" bash -c '! id -nG carol | grep -qw sysops'
for u in alice bob carol; do check "$u 비밀번호" pw_ok "$u"; done
check "alice 최대 90일" bash -c '[[ $(getent shadow alice | cut -d: -f5) == 90 ]]'
check "alice 경고 7일" bash -c '[[ $(getent shadow alice | cut -d: -f6) == 7 ]]'
check "sysops NOPASSWD sudo" bash -c 'sudo -l -U alice | grep -q "NOPASSWD: ALL"'
check "/etc/sudoers.d 문법 정상" visudo -cq
check "/shared/sysops 그룹 sysops" bash -c '[[ $(stat -c %G /shared/sysops) == sysops ]]'
check "/shared/sysops 권한 3770 (SGID+sticky+rwxrwx---)" bash -c '[[ $(stat -c %a /shared/sysops) == 3770 ]]'
check "새 파일 그룹 자동 sysops" bash -c '
  f=$(runuser -u alice -- mktemp /shared/sysops/t.XXXX) && g=$(stat -c %G "$f"); rm -f "$f"; [[ $g == sysops ]]'
check "login.defs PASS_MAX_DAYS 60" grep -Eq '^PASS_MAX_DAYS[[:space:]]+60$' /etc/login.defs
summary
