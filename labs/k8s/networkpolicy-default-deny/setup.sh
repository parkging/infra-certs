#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_kubectl
kc delete ns lab-np --ignore-not-found --wait=true >/dev/null
kc create ns lab-np >/dev/null
kc -n lab-np create deployment web --image=nginx:1.27 --port=80 >/dev/null
kc -n lab-np expose deployment web --port=80 >/dev/null
kc -n lab-np run client-front --image=busybox:1.36 -l role=frontend -- sleep 1d >/dev/null
kc -n lab-np run client-other --image=busybox:1.36 -l role=other -- sleep 1d >/dev/null
kc -n lab-np wait --for=condition=Ready pod --all --timeout=120s >/dev/null
info "setup 완료. 정책 적용 전에는 두 클라이언트 모두 접근 가능:"
for c in client-front client-other; do
  kc -n lab-np exec "$c" -- wget -qO- -T 3 http://web >/dev/null 2>&1 && echo "  $c → web: OK" || echo "  $c → web: FAIL"
done
