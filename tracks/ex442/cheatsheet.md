# EX442 치트시트

| 영역 | 명령 |
|---|---|
| 개요 | `vmstat 1`, `mpstat -P ALL 1`, `iostat -xz 1`, `pidstat -urd 1`, `sar -A` |
| PCP | `pmstat`, `pmrep :vmstat`, `pmval <metric>`, `pminfo`, `pcp atop` |
| 하드웨어 | `lscpu`, `lstopo`(hwloc), `numactl -H`, `dmidecode`, `dmesg` |
| sysctl | `sysctl -a`, `/etc/sysctl.d/`, `sysctl --system` |
| 모듈 파라미터 | `modinfo -p`, `/sys/module/*/parameters/`, `/etc/modprobe.d/` |
| tuned | `tuned-adm list/active/profile/verify` |
| 우선순위 | `nice`, `renice`, `chrt`, `taskset` |
| cgroups/systemd | `systemctl set-property`, `systemd-cgtop`, `systemd-run -p` |
| 메모리 | `/proc/meminfo`, `vm.nr_hugepages`, THP sysfs, `vm.overcommit_*`, `vm.swappiness`, `ipcs -l`, `kernel.shm*` |
| NUMA | `numastat`, `numactl --membind`, `numad` |
| 디스크 | `/sys/block/*/queue/scheduler`, `read_ahead_kb`, `vm.dirty_*` |
| 네트워크 | `net.core.{r,w}mem_max`, `net.ipv4.tcp_{r,w}mem`, `net.core.rmem_default`, `ethtool -g/-k/-l` |
| 분석 | `perf top`, `perf stat`, `perf record -g`, `valgrind`, `stap`, `/usr/share/bcc/tools/*`, `bpftrace` |

**BDP**: 대역폭(bytes/s) × RTT(s). 예) 1 Gbit/s, RTT 100ms → 125,000,000 × 0.1 = 12.5 MB → `rmem_max`/`wmem_max` 및 `tcp_rmem`/`tcp_wmem`의 max를 이 이상으로.
