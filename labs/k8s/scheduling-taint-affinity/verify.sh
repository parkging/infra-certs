#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_kubectl
echo "verify: scheduling-taint-affinity"
node=$(cat "$HOME/.lab/sched-node" 2>/dev/null) || die "setup.sh 먼저"
export node
jp() { kc "${@:2}" -o jsonpath="$1"; }; export -f jp kc
check "노드 라벨 disktype=ssd" bash -c '[[ $(jp "{.metadata.labels.disktype}" get node $node) == ssd ]]'
check "노드 taint dedicated=batch:NoSchedule" bash -c 'jp "{range .spec.taints[*]}{.key}={.value}:{.effect}{\"\n\"}{end}" get node $node | grep -qx "dedicated=batch:NoSchedule"'
check "batch-job Running" bash -c '[[ $(jp "{.status.phase}" -n lab-sched get pod batch-job) == Running ]]'
check "batch-job 이 대상 노드에" bash -c '[[ $(jp "{.spec.nodeName}" -n lab-sched get pod batch-job) == $node ]]'
check "required node affinity disktype=ssd" bash -c '
  jp "{.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[*].matchExpressions[*].key}" -n lab-sched get pod batch-job | grep -qw disktype'
check "toleration dedicated" bash -c 'jp "{.spec.tolerations[*].key}" -n lab-sched get pod batch-job | grep -qw dedicated'
check "requests cpu 100m / mem 64Mi" bash -c '[[ $(jp "{.spec.containers[0].resources.requests.cpu}/{.spec.containers[0].resources.requests.memory}" -n lab-sched get pod batch-job) == 100m/64Mi ]]'
check "limits mem 128Mi" bash -c '[[ $(jp "{.spec.containers[0].resources.limits.memory}" -n lab-sched get pod batch-job) == 128Mi ]]'
check "QoS Burstable" bash -c '[[ $(jp "{.status.qosClass}" -n lab-sched get pod batch-job) == Burstable ]]'
check "normal 은 다른 노드에서 Running" bash -c '
  [[ $(jp "{.status.phase}" -n lab-sched get pod normal) == Running && $(jp "{.spec.nodeName}" -n lab-sched get pod normal) != $node ]]'
summary
