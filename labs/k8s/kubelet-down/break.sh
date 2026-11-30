#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
[[ -f /root/.lab-kubelet/config.yaml ]] || die "setup.sh 먼저"
# 1) CA 경로 오타  2) 서비스 disable + stop
sed -i -E 's|^(\s*clientCAFile:\s*).*|\1/etc/kubernetes/pki/ca.cert|' /var/lib/kubelet/config.yaml
systemctl disable -q --now kubelet
info "장애가 주입됐습니다. 노드가 NotReady 가 될 때까지 1분 정도 걸릴 수 있습니다."
