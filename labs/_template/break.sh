#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root

# TODO: 장애 주입. 무엇을 바꿨는지 출력하지 않는다.
info "장애가 주입됐습니다. README의 증상을 보고 해결하세요."
