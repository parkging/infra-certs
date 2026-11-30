#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: memory-limit"
check "원본 unit 파일 그대로" bash -c '[[ $(sha256sum /etc/systemd/system/lab-hog.service | cut -d" " -f1) == $(cat /root/.lab-hog-sum) ]]'
check "lab-hog 가 lab-batch.slice 소속" bash -c '[[ $(systemctl show -p Slice --value lab-hog.service) == lab-batch.slice ]]'
check "실제 cgroup 경로도 lab-batch.slice" bash -c 'systemctl show -p ControlGroup --value lab-hog.service | grep -q "/lab-batch.slice/"'
check "slice CPUQuota=30%" bash -c '[[ $(systemctl show -p CPUQuotaPerSecUSec --value lab-batch.slice) == 300ms ]]'
check "slice MemoryMax=300M" bash -c '[[ $(systemctl show -p MemoryMax --value lab-batch.slice) == $((300*1024*1024)) ]]'
check "service MemoryHigh=200M" bash -c '[[ $(systemctl show -p MemoryHigh --value lab-hog.service) == $((200*1024*1024)) ]]'
check "설정이 영구 위치에 있음 (/etc, runtime 아님)" bash -c '
  ! systemctl show -p DropInPaths --value lab-hog.service lab-batch.slice | tr " " "\n" | grep -q "^/run/"'
check "서비스 실행 중" systemctl is-active -q lab-hog.service
check "부팅 시 시작" systemctl is-enabled -q lab-hog.service
summary
