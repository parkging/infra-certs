#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: root-password-recovery"
check "root 비밀번호가 Lab-Root-2026!" python3 -c '
import crypt, sys
h = next(l.split(":")[1] for l in open("/etc/shadow") if l.startswith("root:"))
sys.exit(0 if crypt.crypt("Lab-Root-2026!", h) == h else 1)'
check "sudo 차단 파일 제거" test ! -e /etc/sudoers.d/zz-lab-deny
check "SELinux enforcing" bash -c '[[ $(getenforce) == Enforcing ]]'
check "/etc/shadow 라벨이 shadow_t" bash -c '[[ $(stat -c %C /etc/shadow | cut -d: -f3) == shadow_t ]]'
summary
