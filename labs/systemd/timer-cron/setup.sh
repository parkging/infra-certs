#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_rhel_like
cat > /usr/local/bin/lab-report <<'X'
#!/bin/bash
echo "$(date -Is) load=$(cut -d' ' -f1 /proc/loadavg)" >> /var/log/lab-report.log
X
chmod 755 /usr/local/bin/lab-report; restorecon -F /usr/local/bin/lab-report
systemctl disable --now lab-report.timer 2>/dev/null || true
rm -f /etc/systemd/system/lab-report.{service,timer} /var/log/lab-report.log
systemctl daemon-reload
id alice2 >/dev/null 2>&1 || useradd alice2
crontab -r -u alice2 2>/dev/null || true
info "setup 완료"
