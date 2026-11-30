#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_kubectl
M=/etc/kubernetes/manifests/kube-apiserver.yaml
[[ -f $M ]] || die "control-plane 노드에서 실행하세요"
mkdir -p /root/.lab-apiserver
cp -a "$M" /root/.lab-apiserver/kube-apiserver.yaml
sha256sum "$M" | cut -d' ' -f1 > /root/.lab-apiserver/sum
info "setup 완료"
