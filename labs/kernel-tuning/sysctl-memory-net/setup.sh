#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_rhel_like
rm -f /etc/sysctl.d/90-lab.conf
sysctl -q vm.nr_hugepages=0 vm.overcommit_memory=0 vm.overcommit_ratio=50
sysctl -n net.ipv4.tcp_rmem | awk '{print $1, $2}' > /root/.lab-tcp-rmem
sysctl -n net.ipv4.tcp_wmem | awk '{print $1, $2}' > /root/.lab-tcp-wmem
sysctl --system >/dev/null
info "setup 완료"
