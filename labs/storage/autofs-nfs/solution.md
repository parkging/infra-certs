# 풀이: autofs-nfs

```bash
showmount -e localhost

# 간접 맵 + 와일드카드
cat > /etc/auto.master.d/rhome.autofs <<'X'
/rhome  /etc/auto.rhome
X
cat > /etc/auto.rhome <<'X'
*  -rw,sync  localhost:/srv/nfs/home/&
X
systemctl enable --now autofs
ls /rhome/u1           # 접근하는 순간 마운트
findmnt /rhome/u1

# fstab
mkdir -p /mnt/nfs-share
echo 'localhost:/srv/nfs/share  /mnt/nfs-share  nfs  defaults,_netdev  0 0' >> /etc/fstab
systemctl daemon-reload
mount -a && findmnt --verify
```

## 포인트

- `auto.master`의 마운트 포인트(`/rhome`)는 autofs가 관리한다. 미리 만들 필요 없다.
- `*` 키 + `&` 치환 = 접근한 이름 그대로 서버 경로에 대입.
- 직접 맵(`/-`)은 절대 경로 하나하나를 지정하는 방식.
- `ls /rhome`이 비어 보여도 정상이다. 이름을 지정해 접근해야 마운트된다 (`browse_mode`로 바꿀 수 있음).
- NFS 서버가 다른 호스트라면 클라이언트 방화벽이 아니라 **서버** 방화벽(`nfs`, `rpc-bind`, `mountd`)이 열려 있어야 한다.
