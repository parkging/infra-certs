#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_kubectl
echo "verify: rbac-serviceaccount"
SA=system:serviceaccount:lab-rbac:reader
can()    { kc auth can-i "$@" --as=$SA >/dev/null 2>&1; }
cannot() { ! can "$@"; }
check "ServiceAccount reader" kc -n lab-rbac get sa reader
check "Role app-reader" kc -n lab-rbac get role app-reader
check "RoleBinding app-reader-binding" kc -n lab-rbac get rolebinding app-reader-binding
check "ClusterRole node-lister" kc get clusterrole node-lister
check "ClusterRoleBinding node-lister-reader" kc get clusterrolebinding node-lister-reader
for v in get list watch; do
  check "pods $v 가능" can $v pods -n lab-rbac
  check "deployments $v 가능" can $v deployments.apps -n lab-rbac
done
check "nodes list 가능" can list nodes
check "pods delete 불가" cannot delete pods -n lab-rbac
check "deployments create 불가" cannot create deployments.apps -n lab-rbac
check "secrets get 불가" cannot get secrets -n lab-rbac
check "default 네임스페이스 pods list 불가" cannot list pods -n default
check "nodes delete 불가" cannot delete nodes
check "viewer Deployment 가 reader SA 사용" bash -c '[[ $(kubectl --kubeconfig ${KUBECONFIG:-/etc/kubernetes/admin.conf} -n lab-rbac get deploy viewer -o jsonpath="{.spec.template.spec.serviceAccountName}") == reader ]]'
summary
