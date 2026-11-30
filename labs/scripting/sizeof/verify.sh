#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
echo "verify: sizeof"
S=/usr/local/bin/sizeof
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir -p "$t/a" "$t/b"; head -c 300000 /dev/zero > "$t/a/f"; touch "$t/file"
export S t
check "실행 가능" test -x "$S"
check "인자 없음 → exit 1" bash -c '"$S" >/dev/null 2>&1; [[ $? == 1 ]]'
check "인자 없음 → Usage 는 stderr, stdout 비어 있음" bash -c '
  out=$("$S" 2>/dev/null); err=$("$S" 2>&1 >/dev/null); [[ -z $out && $err == Usage:* ]]'
check "디렉터리 크기 출력 형식" bash -c '[[ $("$S" "$t/a" 2>/dev/null) == "$t/a: $(du -sk "$t/a" | cut -f1)" ]]'
check "여러 인자 순서대로" bash -c '[[ $("$S" "$t/a" "$t/b" 2>/dev/null | cut -d: -f1 | paste -sd,) == "$t/a,$t/b" ]]'
check "정상 → exit 0" "$S" "$t/a" "$t/b"
check "비디렉터리 → stderr 메시지, 계속 처리, exit 2" bash -c '
  out=$("$S" "$t/file" "$t/b" 2>/dev/null); rc=$?
  err=$("$S" "$t/file" "$t/b" 2>&1 >/dev/null)
  [[ $rc == 2 && $err == "$t/file: not a directory" && $out == "$t/b: "* ]]'
check "공백 포함 경로" bash -c 'mkdir -p "$t/with space"; [[ $("$S" "$t/with space" 2>/dev/null) == "$t/with space: "* ]]'
summary
