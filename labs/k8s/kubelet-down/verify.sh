#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: kubelet-down"
check "kubelet 실행 중" systemctl is-active -q kubelet
check "kubelet enabled" systemctl is-enabled -q kubelet
check "clientCAFile 이 존재하는 파일" bash -c 'f=$(awk "/clientCAFile:/{print \$2}" /var/lib/kubelet/config.yaml); [[ -f $f ]]'
check "노드 Ready" bash -c '
  for i in $(seq 1 12); do
    s=$(kubectl --kubeconfig /etc/kubernetes/kubelet.conf get node "$(hostname)" \
        -o jsonpath="{.status.conditions[?(@.type==\"Ready\")].status}" 2>/dev/null)
    [[ $s == True ]] && exit 0; sleep 5
  done; exit 1'
summary
