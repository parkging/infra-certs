#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root

# 영구 규칙과 실제 라벨을 모두 망가뜨린다
semanage fcontext -d '/srv/web(/.*)?' 2>/dev/null || true
semanage fcontext -a -t var_t '/srv/web(/.*)?' 2>/dev/null || true
restorecon -R /srv/web
semanage port -d -t http_port_t -p tcp 8088 2>/dev/null || true
systemctl disable -q httpd
systemctl restart httpd 2>/dev/null || true

info "장애가 주입됐습니다. README의 증상을 보고 해결하세요."
