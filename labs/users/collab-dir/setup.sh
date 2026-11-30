#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_rhel_like
users=(alice bob carol)
if [[ ${1:-} == --reset ]]; then
  for u in "${users[@]}"; do userdel -r "$u" 2>/dev/null || true; done
  groupdel sysops 2>/dev/null || true
  rm -rf /shared/sysops /etc/sudoers.d/*sysops*
  sed -i -E 's/^PASS_MAX_DAYS.*/PASS_MAX_DAYS\t99999/' /etc/login.defs
  info "초기화 완료"
fi
for u in "${users[@]}"; do
  id "$u" >/dev/null 2>&1 && die "사용자 $u 가 이미 있습니다. 실습 VM이 맞다면 --reset"
done
getent group sysops >/dev/null && die "그룹 sysops 가 이미 있습니다. --reset"
info "setup 완료"
