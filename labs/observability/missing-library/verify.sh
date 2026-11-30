#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: missing-library"
check "jq 동작" bash -c 'echo "{\"a\":1}" | jq -e ".a == 1"'
check "ldd 에 not found 없음" bash -c '! ldd "$(command -v jq)" | grep -q "not found"'
check "jq 패키지 무결성 (rpm -V)" rpm -V jq
if [[ -s /root/.lab-ml-pkg ]]; then
  pkg=$(cat /root/.lab-ml-pkg)
  check "$pkg 패키지 무결성 (rpm -V)" rpm -V "$pkg"
fi
summary
