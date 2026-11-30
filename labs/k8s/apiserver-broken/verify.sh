#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: apiserver-broken"
M=/etc/kubernetes/manifests/kube-apiserver.yaml
check "etcd-servers 포트 2379" grep -Eq -- '--etcd-servers=https://[^ ]+:2379' "$M"
check "client-ca-file 이 존재하는 파일" bash -c "f=\$(grep -oE -- '--client-ca-file=[^ ]+' $M | cut -d= -f2); [[ -f \$f ]]"
check "manifests 디렉터리에 다른 파일 없음" bash -c '
  [[ -z $(find /etc/kubernetes/manifests -maxdepth 1 -type f ! -name "etcd.yaml" ! -name "kube-apiserver.yaml" ! -name "kube-controller-manager.yaml" ! -name "kube-scheduler.yaml") ]]'
check "manifest 가 원본과 동일 (해당 줄만 고침)" bash -c '[[ $(sha256sum '"$M"' | cut -d" " -f1) == $(cat /root/.lab-apiserver/sum) ]]'
check "apiserver readyz" bash -c 'for i in $(seq 1 24); do kubectl --kubeconfig /etc/kubernetes/admin.conf get --raw /readyz >/dev/null 2>&1 && exit 0; sleep 5; done; exit 1'
check "kubectl get nodes" kubectl --kubeconfig /etc/kubernetes/admin.conf get nodes
summary
