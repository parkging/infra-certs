# 풀이: sysctl-memory-net

## 계산

- BDP = 10 Gbit/s ÷ 8 × 0.040 s = 1.25 GB/s × 0.04 = **50,000,000 바이트** (약 48 MiB) → 64 MiB(67108864) 선택
- shmall = 8 GiB ÷ 4 KiB = 8589934592 ÷ 4096 = **2097152** 페이지 (`getconf PAGE_SIZE`로 페이지 크기 확인)
- shmmax = 4 GiB = **4294967296** 바이트

```bash
sysctl net.ipv4.tcp_rmem net.ipv4.tcp_wmem      # 현재 min/default 확인 (예: 4096 131072 6291456)

cat > /etc/sysctl.d/90-lab.conf <<'X'
vm.nr_hugepages = 128
kernel.shmmax = 4294967296
kernel.shmmni = 8192
kernel.shmall = 2097152
net.core.rmem_max = 67108864
net.core.wmem_max = 67108864
net.ipv4.tcp_rmem = 4096 131072 67108864
net.ipv4.tcp_wmem = 4096 16384 67108864
vm.overcommit_memory = 2
vm.overcommit_ratio = 80
X
sysctl -p /etc/sysctl.d/90-lab.conf
grep -E 'HugePages_Total|CommitLimit' /proc/meminfo
ipcs -l
```

## 함정

- tcp_rmem/tcp_wmem은 세 값을 모두 써야 한다. 기존 min/default를 확인하고 옮겨 적는다.
- hugepages는 부팅 후 시간이 지나 메모리가 조각나면 다 확보하지 못할 수 있다. `HugePages_Total`이 요청보다 작으면 일찍 예약하거나(부트 인자 `hugepages=128`) 캐시를 비운 뒤 재시도.
- `overcommit_memory=2`를 테스트 VM에서 너무 낮게 잡으면 새 프로세스가 `Cannot allocate memory`로 실패한다. 실습이 끝나면 파일을 지우고 `sysctl --system`. 런타임 값은 기본값으로 돌아가지 않으므로 `sysctl vm.overcommit_memory=0`도 함께 실행한다.
- tuned 프로파일이 같은 키를 설정하면 tuned가 이긴다 → `tuned-adm verify`.
