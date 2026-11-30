#!/usr/bin/env bash
# 사용법: scripts/new-lab.sh <주제> <실습이름>
#   예)   scripts/new-lab.sh boot fstab-typo
set -euo pipefail
[[ $# -eq 2 ]] || { echo "사용법: $0 <주제> <실습이름>" >&2; exit 1; }

root=$(cd "$(dirname "$0")/.." && pwd)
topic=$1 name=$2
dst="$root/labs/$topic/$name"

[[ -e $dst ]] && { echo "이미 있음: $dst" >&2; exit 1; }
mkdir -p "$dst"
cp "$root"/labs/_template/* "$dst"/
sed -i "s/__NAME__/$name/g; s/__TOPIC__/$topic/g" "$dst"/*
chmod +x "$dst"/*.sh
echo "생성: labs/$topic/$name"
echo "labs/README.md 실습 목록에 추가하는 것 잊지 마세요."
