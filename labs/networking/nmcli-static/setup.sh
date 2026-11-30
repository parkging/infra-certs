#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_rhel_like
systemctl is-active -q NetworkManager || die "NetworkManager가 실행 중이 아닙니다"
dnf -y -q install firewalld >/dev/null
systemctl enable -q --now firewalld
nmcli -t -f NAME con show | grep -qx lab-static && nmcli con delete lab-static >/dev/null
sed -i '/labhost/d' /etc/hosts
firewall-cmd -q --permanent --remove-port=8443/tcp 2>/dev/null || true
firewall-cmd -q --reload
info "setup 완료"
