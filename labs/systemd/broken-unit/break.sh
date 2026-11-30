#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
systemctl disable --now lab-agent.service 2>/dev/null
chmod 644 /usr/local/bin/lab-agent                                   # 실행 권한 제거 → 203/EXEC
sed -i 's/^User=labagent/User=lab-agent/' /etc/systemd/system/lab-agent.service   # 217/USER
chown root:root /var/lib/lab-agent && chmod 755 /var/lib/lab-agent                 # 쓰기 불가
sed -i '/^\[Install\]/,$d' /etc/systemd/system/lab-agent.service                    # enable 불가
systemctl daemon-reload
systemctl start lab-agent.service 2>/dev/null || true
info "장애가 주입됐습니다. README의 증상을 보고 해결하세요."
