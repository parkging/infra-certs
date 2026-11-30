#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
u=$(cat /root/.lab-rpr-user 2>/dev/null) || die "setup.sh 먼저"
head -c 32 /dev/urandom | base64 | passwd --stdin root >/dev/null
echo "$u ALL=(ALL) !ALL" > /etc/sudoers.d/zz-lab-deny
chmod 440 /etc/sudoers.d/zz-lab-deny
info "장애가 주입됐습니다. 콘솔에서 재부팅해 복구하세요."
