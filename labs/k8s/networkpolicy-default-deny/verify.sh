#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_kubectl
echo "verify: networkpolicy-default-deny"
K="kubectl --kubeconfig ${KUBECONFIG:-/etc/kubernetes/admin.conf} -n lab-np"
check "default-deny-ingress 존재" $K get netpol default-deny-ingress
check "default-deny-ingress 가 모든 Pod 대상 + Ingress" bash -c "
  [[ \$($K get netpol default-deny-ingress -o jsonpath='{.spec.podSelector}') == '{}' ]] &&
  $K get netpol default-deny-ingress -o jsonpath='{.spec.policyTypes}' | grep -q Ingress"
check "allow-front-to-web 존재" $K get netpol allow-front-to-web
check "client-front → web 성공" $K exec client-front -- wget -qO- -T 3 http://web
check "client-other → web 차단" bash -c "! $K exec client-other -- wget -qO- -T 3 http://web"
check "allow-front-to-web 허용 포트가 TCP 80" bash -c "
  $K get netpol allow-front-to-web -o jsonpath='{.spec.ingress[*].ports[*].port}' | grep -qx 80"
summary
