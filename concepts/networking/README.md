# 네트워크 스택 (NetworkManager, 라우팅, nftables/firewalld, 커널 경로)

## 핵심 모델

### 설정 계층 (RHEL 10)

```
nmcli / nmtui / Cockpit / nmstate
  └─ NetworkManager (데몬)
       └─ connection profile  /etc/NetworkManager/system-connections/*.nmconnection (keyfile)
            └─ device (eth0, ens3 ...) 에 활성화 → 커널에 주소·경로 반영 (ip addr / ip route 로 보임)
```

- **connection ≠ device.** 한 장치에 여러 profile이 있을 수 있고 하나만 활성.
- RHEL 10에서 `ifcfg-*` 형식(network-scripts)은 쓰지 않는다. keyfile이 표준.
- `ip` 명령으로 바꾼 것은 **런타임만**. 재부팅·재활성화하면 NM profile 값으로 돌아간다.

### 패킷이 지나가는 길 (수신)

```
NIC → 드라이버(링 버퍼, IRQ/NAPI) → netfilter PREROUTING
   → 라우팅 결정 ─┬─ 로컬: INPUT → 소켓 수신 버퍼 → 애플리케이션
                  └─ 포워딩: FORWARD → POSTROUTING → 다른 NIC
```

방화벽(firewalld)은 이 netfilter 훅에 **nftables 규칙**을 넣는다. RHEL 10에서 iptables는 nftables 호환 계층(`iptables-nft`)이다.

### firewalld 모델

- **zone**: 신뢰 수준별 규칙 묶음. 인터페이스나 소스 IP가 zone에 묶인다. 기본 zone은 보통 `public`.
- 서비스(`--add-service=http`) 또는 포트(`--add-port=8088/tcp`) 단위로 허용.
- `--permanent` 없이 넣으면 런타임만, 넣으면 영구만 → 둘 다 하려면 `--permanent` 후 `--reload`(또는 `--runtime-to-permanent`).

## 주요 명령·파일

| 목적 | 명령 |
|---|---|
| 장치·연결 상태 | `nmcli device status`, `nmcli connection show` (`-a` 활성만) |
| 고정 IPv4 | `nmcli con mod ens3 ipv4.method manual ipv4.addresses 10.10.10.11/24 ipv4.gateway 10.10.10.1 ipv4.dns 10.10.10.1` |
| IPv6 추가 | `nmcli con mod ens3 ipv6.method manual ipv6.addresses fd00:10::11/64` |
| 반영 | `nmcli con up ens3` |
| 새 연결 | `nmcli con add con-name lab ifname ens4 type ethernet ipv4.method manual ipv4.addresses ...` |
| 부팅 시 자동 연결 | `nmcli con mod ens3 connection.autoconnect yes` |
| 호스트명 | `hostnamectl set-hostname rhel-a.lab.example` |
| 이름 해석 | `/etc/hosts`, `/etc/resolv.conf`(NM이 관리), `getent hosts name`, `dig` |
| 주소·경로 | `ip -br a`, `ip r`, `ip route get 8.8.8.8` |
| 소켓 | `ss -tulpn`, `ss -tni` (TCP 내부 상태: cwnd, rtt) |
| 연결성 | `ping`, `tracepath`, `mtr`, `nc -zv host 443`, `curl -v` |
| 패킷 캡처 | `tcpdump -i ens3 -nn port 8088`, `-w file.pcap` |
| firewalld | `firewall-cmd --list-all`, `--get-active-zones`, `--add-service=http --permanent`, `--reload` |
| nftables 실제 규칙 | `nft list ruleset` |
| 커널 통계 | `ip -s link`, `nstat -az`, `ethtool -S ens3` |

## 자주 망가지는 지점과 복구 (EX342)

계층을 아래부터 확인한다:

| 층 | 확인 | 흔한 원인 |
|---|---|---|
| 링크 | `ip -br link`, `ethtool ens3` (Link detected) | 장치 down, 케이블/가상 NIC 분리 |
| 주소 | `ip -br a` | profile 비활성, 잘못된 prefix, IP 충돌(`arping -D`) |
| 경로 | `ip r`, `ip route get <dst>` | 기본 게이트웨이 없음/틀림, 중복 경로 |
| 이름 | `getent hosts`, `dig` | resolv.conf DNS 틀림, `/etc/nsswitch.conf` |
| 방화벽 | `firewall-cmd --list-all`, `nft list ruleset` | 포트 미개방, 잘못된 zone |
| 서비스 | `ss -tlnp` | 127.0.0.1에만 listen, 서비스 미기동 |
| SELinux | `ausearch -m AVC` | 포트 라벨 → [selinux](../selinux/README.md) |

- "로컬에선 curl 되는데 밖에서 안 됨" → listen 주소, 방화벽.
- "IP로는 되는데 이름으로 안 됨" → DNS.
- `tcpdump`로 SYN이 들어오는지 / SYN-ACK가 나가는지 보면 어느 쪽 문제인지 갈린다.

## 튜닝 포인트 (EX442)

- **BDP(대역폭×RTT)** 로 소켓 버퍼 산정: 1 Gbit/s × 50 ms = 6.25 MB
  - `net.core.rmem_max`, `net.core.wmem_max`
  - `net.ipv4.tcp_rmem`, `net.ipv4.tcp_wmem` (min default max)
- UDP: `net.core.rmem_default`, `net.ipv4.udp_mem`, 드롭 확인 `nstat | grep -i udp` (`UdpRcvbufErrors`)
- 수신 백로그: `net.core.netdev_max_backlog`, `net.core.somaxconn`
- 혼잡 제어: `net.ipv4.tcp_congestion_control` (cubic, bbr)
- NIC: 링 버퍼 `ethtool -g/-G`, offload `ethtool -k/-K`, 큐/RSS `ethtool -l/-L`, IRQ affinity
- 측정: `iperf3`, `ss -ti`

## K8s 노드에서는

- **Pod 네트워크**: CNI가 Pod마다 network namespace + veth 쌍을 만든다. 노드에서 `ip netns`(또는 `lsns -t net`), `ip link | grep veth`.
- **Service**: kube-proxy가 nftables/iptables(또는 IPVS) 규칙으로 ClusterIP → Pod IP DNAT. `nft list ruleset | grep -i kube`.
- kubeadm 사전 준비: `br_netfilter`, `overlay` 모듈, `net.ipv4.ip_forward=1`, `net.bridge.bridge-nf-call-iptables=1`.
- firewalld가 켜진 노드는 apiserver(6443), kubelet(10250), etcd(2379-2380), NodePort(30000-32767), CNI 포트(VXLAN 8472/udp 등)를 열어야 한다.
- CoreDNS 문제 → Pod 안에서 `nslookup kubernetes.default`, `/etc/resolv.conf`의 search 도메인 확인.
- MTU: 오버레이 CNI는 노드 MTU보다 작아야 한다(VXLAN이면 -50).

## 관련 실습

- [networking/nmcli-static](../../labs/networking/nmcli-static/README.md)
- [kernel-tuning/sysctl-memory-net](../../labs/kernel-tuning/sysctl-memory-net/README.md) (TCP 버퍼)
- [k8s/networkpolicy-default-deny](../../labs/k8s/networkpolicy-default-deny/README.md)
