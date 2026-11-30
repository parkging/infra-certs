# shellcheck shell=bash
# labs 공통 함수. 각 스크립트에서:
#   source "$(dirname "$0")/../../_lib/common.sh"

set -o pipefail

_PASS=0
_FAIL=0

c_ok=$'\e[32m'; c_ng=$'\e[31m'; c_dim=$'\e[2m'; c_rst=$'\e[0m'
[[ -t 1 ]] || { c_ok=; c_ng=; c_dim=; c_rst=; }

info() { echo "${c_dim}==>${c_rst} $*"; }
die()  { echo "${c_ng}ERROR:${c_rst} $*" >&2; exit 1; }

require_root() { [[ $EUID -eq 0 ]] || die "root로 실행하세요 (sudo)"; }

require_rhel_like() {
  [[ -r /etc/os-release ]] || die "/etc/os-release 없음"
  # shellcheck disable=SC1091
  . /etc/os-release
  [[ " ${ID} ${ID_LIKE:-} " == *" rhel "* || "$ID" == "rhel" ]] \
    || die "RHEL 계열에서만 실행 (현재: ${PRETTY_NAME:-unknown})"
}

# check "설명" 명령...   → 명령이 성공하면 PASS
check() {
  local desc=$1; shift
  if "$@" >/dev/null 2>&1; then
    echo "  ${c_ok}PASS${c_rst} $desc"; ((_PASS++)) || true
  else
    echo "  ${c_ng}FAIL${c_rst} $desc"; ((_FAIL++)) || true
  fi
}

# 채점 결과 출력 후 종료 코드 반환
summary() {
  echo
  echo "결과: ${_PASS} pass / ${_FAIL} fail"
  [[ $_FAIL -eq 0 ]]
}

require_cmd() {
  local c
  for c in "$@"; do command -v "$c" >/dev/null 2>&1 || die "명령 없음: $c"; done
}

# K8s 실습: admin kubeconfig로 kubectl 실행
kc() {
  local cfg=${KUBECONFIG:-/etc/kubernetes/admin.conf}
  kubectl --kubeconfig "$cfg" "$@"
}
require_kubectl() {
  require_cmd kubectl
  kc get --raw /readyz >/dev/null 2>&1 \
    || die "kubectl로 클러스터 접근 불가 (KUBECONFIG 또는 /etc/kubernetes/admin.conf 확인)"
}

# 스토리지 실습용 빈 디스크. LAB_DISK 환경변수로 지정 (기본 /dev/vdb)
lab_disk() {
  local d=${LAB_DISK:-/dev/vdb}
  [[ -b $d ]] || die "실습 디스크 없음: $d  (LAB_DISK=/dev/sdX 로 지정)"
  echo "$d"
}
