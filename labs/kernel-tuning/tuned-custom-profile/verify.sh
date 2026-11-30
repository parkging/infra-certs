#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: tuned-custom-profile"
conf=$(ls /etc/tuned/profiles/lab-db/tuned.conf /etc/tuned/lab-db/tuned.conf 2>/dev/null | head -1)
check "lab-db 프로파일 파일 존재" test -n "$conf"
check "throughput-performance 상속" grep -Eq '^include[[:space:]]*=[[:space:]]*throughput-performance' "${conf:-/nonexistent}"
check "활성 프로파일 lab-db" bash -c 'tuned-adm active | grep -qw lab-db'
check "tuned-adm verify 통과" tuned-adm verify
check "vm.swappiness=10" bash -c '[[ $(sysctl -n vm.swappiness) == 10 ]]'
check "vm.dirty_background_ratio=5" bash -c '[[ $(sysctl -n vm.dirty_background_ratio) == 5 ]]'
check "vm.dirty_ratio=20" bash -c '[[ $(sysctl -n vm.dirty_ratio) == 20 ]]'
check "THP never" grep -q '\[never\]' /sys/kernel/mm/transparent_hugepage/enabled
check "sysctl.d 에 중복 설정 없음" bash -c '! grep -rqsE "^[[:space:]]*vm\.(swappiness|dirty_ratio|dirty_background_ratio)" /etc/sysctl.d/ /etc/sysctl.conf'
summary
