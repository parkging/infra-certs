#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_rhel_like
dnf -y -q install jq >/dev/null
echo '{"a":1}' | jq -e '.a == 1' >/dev/null || die "jq 동작 확인 실패"
info "setup 완료"
