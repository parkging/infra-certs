#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_rhel_like
dnf -y -q install tuned >/dev/null
systemctl enable -q --now tuned
rm -rf /etc/tuned/lab-db /etc/tuned/profiles/lab-db
rm -f /etc/sysctl.d/*lab-db*
tuned-adm profile "$(tuned-adm recommend)"
info "setup 완료. 현재 프로파일: $(tuned-adm active | cut -d: -f2-)"
info "사용자 프로파일 디렉터리 후보: /etc/tuned/profiles/ (RHEL 10) 또는 /etc/tuned/ — man tuned-profiles 로 확인"
