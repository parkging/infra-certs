#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_kubectl
node=${LAB_NODE:-$(kc get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}')}
[[ -n $node ]] || die "워커 노드를 찾지 못했습니다. LAB_NODE 로 지정하세요"
(( $(kc get nodes -l '!node-role.kubernetes.io/control-plane' --no-headers | wc -l) >= 2 )) || die "워커 노드가 2대 이상 필요합니다"
kc delete ns lab-sched --ignore-not-found --wait=true >/dev/null
kc label node "$node" disktype- >/dev/null 2>&1 || true
kc taint node "$node" dedicated=batch:NoSchedule- >/dev/null 2>&1 || true
kc create ns lab-sched >/dev/null
mkdir -p "$HOME/.lab"; echo "$node" > "$HOME/.lab/sched-node"
info "setup 완료. LAB_NODE=$node"
