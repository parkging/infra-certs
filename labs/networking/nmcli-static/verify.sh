#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: nmcli-static"
check "연결 lab-static 존재, dummy 타입" bash -c '[[ $(nmcli -g connection.type con show lab-static) == dummy ]]'
check "장치 lab0" bash -c '[[ $(nmcli -g connection.interface-name con show lab-static) == lab0 ]]'
check "IPv4 manual 10.99.0.10/24" bash -c '[[ $(nmcli -g ipv4.method con show lab-static) == manual && $(nmcli -g ipv4.addresses con show lab-static) == 10.99.0.10/24 ]]'
check "IPv6 manual + lab0 에 fd00:99::10/64 적용" bash -c '[[ $(nmcli -g ipv6.method con show lab-static) == manual ]] && ip -6 addr show lab0 | grep -q "fd00:99::10/64"'
check "DNS search lab.example" bash -c 'nmcli -g ipv4.dns-search con show lab-static | grep -qw lab.example'
check "autoconnect yes" bash -c '[[ $(nmcli -g connection.autoconnect con show lab-static) == yes ]]'
check "lab0 에 10.99.0.10 실제 적용" bash -c 'ip -4 -br addr show lab0 | grep -q 10.99.0.10/24'
check "labhost.lab.example → 10.99.0.10" bash -c '[[ $(getent hosts labhost.lab.example | awk "{print \$1}") == 10.99.0.10 ]]'
check "8443/tcp 런타임 허용" bash -c 'firewall-cmd --list-ports | grep -qw 8443/tcp'
check "8443/tcp 영구 허용" bash -c 'firewall-cmd --permanent --list-ports | grep -qw 8443/tcp'
summary
