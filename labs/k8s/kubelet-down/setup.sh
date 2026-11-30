#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
require_cmd kubectl crictl
[[ -f /var/lib/kubelet/config.yaml ]] || die "kubeadm 노드가 아닙니다"
kubectl --kubeconfig /etc/kubernetes/kubelet.conf get node "$(hostname)" >/dev/null 2>&1 \
  || die "kubelet 자격으로 노드 조회 실패 (노드 이름이 hostname 과 다른지 확인)"
mkdir -p /root/.lab-kubelet
cp -a /var/lib/kubelet/config.yaml /root/.lab-kubelet/
cp -a /var/lib/kubelet/kubeadm-flags.env /root/.lab-kubelet/ 2>/dev/null || true
info "setup 완료"
