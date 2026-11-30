#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_rhel_like
[[ $(getenforce) == Enforcing ]] || die "SELinux enforcing 상태에서 시작하세요"
[[ -n ${SUDO_USER:-} ]] || die "sudo로 실행하세요 (복구 대상 사용자를 알아야 함)"
echo "$SUDO_USER" > /root/.lab-rpr-user
info "setup 완료. 대상 사용자: $SUDO_USER"
