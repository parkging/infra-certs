#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
require_kubectl
[[ -f /etc/kubernetes/manifests/etcd.yaml ]] || die "control-plane 노드(stacked etcd)에서 실행하세요"
require_cmd etcdctl
rm -f /opt/lab-backup/etcd-snap.db
kc create ns lab-etcd --dry-run=client -o yaml | kc apply -f - >/dev/null
kc -n lab-etcd create configmap precious --from-literal=answer=42 --dry-run=client -o yaml | kc apply -f - >/dev/null
info "setup 완료. 과제 1(스냅샷)을 수행한 뒤 break.sh 를 실행하세요."
info "etcdctl/etcdutl 이 없으면 etcd 릴리스 바이너리를 /usr/local/bin 에 설치하세요."
