#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: broken-unit"
check "실행 중" systemctl is-active -q lab-agent.service
check "부팅 시 자동 시작 (enabled)" bash -c '[[ $(systemctl is-enabled lab-agent.service) == enabled ]]'
check "labagent 사용자로 실행" bash -c '
  pid=$(systemctl show -p MainPID --value lab-agent.service)
  [[ $pid -gt 0 && $(ps -o user= -p "$pid") == labagent ]]'
check "패키지 경로에 unit 없음 (/etc 에서 관리)" test ! -e /usr/lib/systemd/system/lab-agent.service
check "heartbeat 갱신 중 (10초 이내)" bash -c '
  sleep 6; t=$(cat /var/lib/lab-agent/heartbeat 2>/dev/null) || exit 1
  (( $(date +%s) - t <= 10 ))'
summary
