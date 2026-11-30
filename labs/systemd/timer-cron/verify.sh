#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: timer-cron"
check "lab-report.service 가 oneshot" bash -c '[[ $(systemctl show -p Type --value lab-report.service) == oneshot ]]'
check "ExecStart 가 /usr/local/bin/lab-report" bash -c 'systemctl show -p ExecStart --value lab-report.service | grep -q /usr/local/bin/lab-report'
check "타이머 활성" systemctl is-active -q lab-report.timer
check "타이머 enabled" systemctl is-enabled -q lab-report.timer
check "Persistent=yes" bash -c '[[ $(systemctl show -p Persistent --value lab-report.timer) == yes ]]'
check "다음 실행 시각이 10분 단위 정각" bash -c '
  n=$(systemctl show -p NextElapseUSecRealtime --value lab-report.timer)
  [[ -n $n ]] && m=$(date -d "$n" +%M) && s=$(date -d "$n" +%S) && (( 10#$m % 10 == 0 && 10#$s == 0 ))'
check "OnCalendar 가 정확히 00,10,…,50분" bash -c '
  c=$(systemctl show -p TimersCalendar --value lab-report.timer | sed -E "s/.*OnCalendar=([^;]+);.*/\1/" | xargs)
  [[ -n $c ]] || exit 1
  mins=$(systemd-analyze calendar --iterations=12 "$c" | grep -oE "[0-9]{2}:[0-9]{2}:[0-9]{2}" | cut -d: -f2 | sort -u | paste -sd,)
  [[ $mins == "00,10,20,30,40,50" ]]'
check "/var/log/lab-report.log 기록 있음" test -s /var/log/lab-report.log
check "alice2 crontab 평일 14:23 logger" bash -c 'crontab -l -u alice2 2>/dev/null | grep -Eq "^23[[:space:]]+14[[:space:]]+\*[[:space:]]+\*[[:space:]]+(1-5|[Mm]on-[Ff]ri)[[:space:]]+.*logger"'
summary
