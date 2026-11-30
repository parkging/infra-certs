#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: sysctl-memory-net"
F=/etc/sysctl.d/90-lab.conf
bdp=$(( 10000000000 / 8 * 40 / 1000 ))   # 50,000,000 bytes
export F bdp
inrange() { (( $1 >= bdp && $1 <= 2*bdp )); }; export -f inrange
key_in_file() { grep -Eq "^[[:space:]]*$1[[:space:]]*=" "$F"; }; export -f key_in_file

check "설정 파일 존재" test -f "$F"
check "vm.nr_hugepages=128 (파일)" key_in_file vm.nr_hugepages
check "HugePages_Total=128 (실제)" bash -c '[[ $(awk "/HugePages_Total/{print \$2}" /proc/meminfo) == 128 ]]'
check "kernel.shmmax=4GiB" bash -c '[[ $(sysctl -n kernel.shmmax) == 4294967296 ]] && key_in_file kernel.shmmax'
check "kernel.shmmni=8192" bash -c '[[ $(sysctl -n kernel.shmmni) == 8192 ]] && key_in_file kernel.shmmni'
check "kernel.shmall=8GiB/4KiB=2097152" bash -c '[[ $(sysctl -n kernel.shmall) == 2097152 ]] && key_in_file kernel.shmall'
check "rmem_max BDP~2BDP" bash -c 'inrange $(sysctl -n net.core.rmem_max) && key_in_file net.core.rmem_max'
check "wmem_max BDP~2BDP" bash -c 'inrange $(sysctl -n net.core.wmem_max) && key_in_file net.core.wmem_max'
check "tcp_rmem max BDP~2BDP, min/default 유지" bash -c '
  read -r a b c < <(sysctl -n net.ipv4.tcp_rmem); inrange "$c" && [[ "$a $b" == "$(cat /root/.lab-tcp-rmem)" ]]'
check "tcp_wmem max BDP~2BDP, min/default 유지" bash -c '
  read -r a b c < <(sysctl -n net.ipv4.tcp_wmem); inrange "$c" && [[ "$a $b" == "$(cat /root/.lab-tcp-wmem)" ]]'
check "overcommit_memory=2" bash -c '[[ $(sysctl -n vm.overcommit_memory) == 2 ]] && key_in_file vm.overcommit_memory'
check "overcommit_ratio=80" bash -c '[[ $(sysctl -n vm.overcommit_ratio) == 80 ]] && key_in_file vm.overcommit_ratio'
summary
