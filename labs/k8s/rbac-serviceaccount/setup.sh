#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_kubectl
kc delete ns lab-rbac --ignore-not-found --wait=true >/dev/null
kc delete clusterrole node-lister --ignore-not-found >/dev/null
kc delete clusterrolebinding node-lister-reader --ignore-not-found >/dev/null
kc create ns lab-rbac >/dev/null
info "setup 완료"
