#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
# jq가 링크하는 라이브러리 중 jq 패키지가 아닌 것 하나를 골라 삭제
lib=$(ldd "$(command -v jq)" | awk '/=>/ {print $3}' | while read -r f; do
        p=$(rpm -qf --qf '%{NAME}\n' "$f" 2>/dev/null) || continue
        [[ $p == jq || $p == glibc* ]] && continue
        echo "$f"; break
      done)
[[ -n $lib ]] || lib=$(rpm -ql jq | grep -m1 '/lib.*\.so\.')
[[ -n $lib ]] || die "대상 라이브러리를 찾지 못함"
real=$(readlink -f "$lib")
rpm -qf --qf '%{NAME}\n' "$real" > /root/.lab-ml-pkg
rm -f "$real" "$lib"
ldconfig
info "장애가 주입됐습니다. README의 증상을 보고 해결하세요."
