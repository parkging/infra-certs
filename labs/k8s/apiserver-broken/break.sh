#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
M=/etc/kubernetes/manifests/kube-apiserver.yaml
[[ -f /root/.lab-apiserver/kube-apiserver.yaml ]] || die "setup.sh 먼저"
# 1) etcd 포트 오타  2) CA 파일 경로 오타
sed -i -E 's#(--etcd-servers=https://[^:]+):2379#\1:2739#' "$M"
sed -i -E 's#(--client-ca-file=/etc/kubernetes/pki/)ca\.crt#\1ca.cert#' "$M"
info "장애가 주입됐습니다. apiserver 가 내려가기까지 30초~1분 걸릴 수 있습니다."
