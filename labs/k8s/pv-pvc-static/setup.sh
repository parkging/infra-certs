#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_kubectl
kc delete ns lab-st --ignore-not-found --wait=true >/dev/null
kc delete pv lab-pv --ignore-not-found >/dev/null
kc create ns lab-st >/dev/null
info "setup 완료"
