#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
umount /data 2>/dev/null || true
# UUID 첫 글자 변경 + 파일시스템 타입 오타
awk '$2=="/data" { c=substr($1,6,1); $1="UUID=" (c=="0" ? "1" : "0") substr($1,7); $3="xsf" } {print}' \
  /etc/fstab > /etc/fstab.tmp && cat /etc/fstab.tmp > /etc/fstab && rm -f /etc/fstab.tmp
systemctl daemon-reload
info "장애가 주입됐습니다. 재부팅 후 증상을 확인하세요: sudo reboot"
