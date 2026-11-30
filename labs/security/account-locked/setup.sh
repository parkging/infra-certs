#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_rhel_like
id devuser >/dev/null 2>&1 || useradd -s /bin/bash devuser
echo 'Dev-Pass-1' | passwd --stdin devuser >/dev/null
usermod -s /bin/bash devuser
chage -E -1 -M 99999 devuser
passwd -u devuser >/dev/null 2>&1 || true
faillock --user devuser --reset
sed -i '/devuser/d' /etc/security/access.conf
info "setup 완료. su - devuser 로 정상 로그인되는지 먼저 확인해 보세요 (일반 사용자 셸에서)."
