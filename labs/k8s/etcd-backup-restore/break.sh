#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
require_kubectl
[[ -s /opt/lab-backup/etcd-snap.db ]] || die "스냅샷(/opt/lab-backup/etcd-snap.db)이 없습니다. 과제 1 먼저."
kc delete ns lab-etcd --wait=true >/dev/null
info "사고 발생: lab-etcd 네임스페이스가 삭제되었습니다. 과제 2를 수행하세요."
