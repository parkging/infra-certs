# 풀이: nmcli-static

```bash
nmcli con add type dummy con-name lab-static ifname lab0 \
  ipv4.method manual ipv4.addresses 10.99.0.10/24 \
  ipv6.method manual ipv6.addresses fd00:99::10/64 \
  ipv4.dns-search lab.example connection.autoconnect yes
nmcli con up lab-static
ip -br a show lab0

echo "10.99.0.10  labhost.lab.example labhost" >> /etc/hosts
getent hosts labhost.lab.example

firewall-cmd --permanent --add-port=8443/tcp
firewall-cmd --reload
firewall-cmd --list-ports
```

## 함정

- `ipv4.addresses`를 주고 `ipv4.method manual`을 빠뜨리면 여전히 auto(DHCP).
- `nmcli con mod` 후에는 `nmcli con up`을 해야 런타임에 반영된다.
- firewalld: `--permanent`만 하면 지금은 안 열려 있고, 빼먹으면 재부팅 후 사라진다.
- 실제 시험에서는 실 NIC를 바꾸게 된다. 원격 세션이 끊길 수 있으니 콘솔에서 작업.
