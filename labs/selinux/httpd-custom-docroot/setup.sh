#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
require_rhel_like

info "패키지 설치"
dnf -y -q install httpd policycoreutils-python-utils curl >/dev/null

[[ $(getenforce) == Enforcing ]] || die "SELinux가 enforcing이어야 합니다 (현재: $(getenforce))"

info "문서 루트와 설정 구성"
mkdir -p /srv/web
echo "hello from /srv/web" > /srv/web/index.html

cat > /etc/httpd/conf.d/lab-docroot.conf <<'CONF'
Listen 8088
<VirtualHost *:8088>
    DocumentRoot /srv/web
    <Directory /srv/web>
        Require all granted
    </Directory>
</VirtualHost>
CONF

# 정상 상태 만들기 (break.sh 전에 한번 동작 확인용)
semanage fcontext -a -t httpd_sys_content_t '/srv/web(/.*)?' 2>/dev/null \
  || semanage fcontext -m -t httpd_sys_content_t '/srv/web(/.*)?'
restorecon -R /srv/web
semanage port -a -t http_port_t -p tcp 8088 2>/dev/null \
  || semanage port -m -t http_port_t -p tcp 8088

if systemctl is-active -q firewalld; then
  firewall-cmd -q --permanent --add-port=8088/tcp && firewall-cmd -q --reload
fi

systemctl enable -q --now httpd
systemctl restart httpd
info "setup 완료. 이제 ./break.sh 를 실행하세요."
