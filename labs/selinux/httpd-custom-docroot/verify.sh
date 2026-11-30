#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root

echo "verify: httpd-custom-docroot"

check "SELinux enforcing 유지" \
  bash -c '[[ $(getenforce) == Enforcing ]]'
check "SELinux 설정 파일도 enforcing" \
  grep -qE '^SELINUX=enforcing' /etc/selinux/config
check "8088/tcp 에 http_port_t 라벨" \
  bash -c 'semanage port -l | awk "\$1==\"http_port_t\"" | grep -qw 8088'
check "/srv/web 영구 규칙이 httpd_sys_content_t" \
  bash -c '[[ $(matchpathcon -n /srv/web/index.html | cut -d: -f3) == httpd_sys_content_t ]]'
check "실제 파일 라벨이 httpd_sys_content_t" \
  bash -c '[[ $(stat -c %C /srv/web/index.html | cut -d: -f3) == httpd_sys_content_t ]]'
check "httpd 부팅 시 자동 시작" systemctl is-enabled -q httpd
check "httpd 실행 중" systemctl is-active -q httpd
check "http://localhost:8088/ 응답 200 + 본문 일치" \
  bash -c 'curl -sf http://localhost:8088/ | grep -q "hello from /srv/web"'

summary
