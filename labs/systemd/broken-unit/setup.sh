#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_rhel_like

id labagent >/dev/null 2>&1 || useradd -r -s /sbin/nologin labagent
install -d -o labagent -g labagent /var/lib/lab-agent
cat > /usr/local/bin/lab-agent <<'SH'
#!/bin/bash
while true; do date +%s > /var/lib/lab-agent/heartbeat; sleep 5; done
SH
chmod 755 /usr/local/bin/lab-agent
restorecon -F /usr/local/bin/lab-agent

cat > /etc/systemd/system/lab-agent.service <<'UNIT'
[Unit]
Description=Lab health agent

[Service]
Type=simple
User=labagent
ExecStart=/usr/local/bin/lab-agent
Restart=on-failure

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now lab-agent.service
info "setup 완료"
