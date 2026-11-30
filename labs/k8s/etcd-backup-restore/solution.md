# 풀이: etcd-backup-restore

## 1) 백업

```bash
# 인증서 경로는 etcd manifest 에서 확인
grep -E 'cert-file|key-file|trusted-ca-file|listen-client-urls' /etc/kubernetes/manifests/etcd.yaml

mkdir -p /opt/lab-backup
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /opt/lab-backup/etcd-snap.db
etcdutl snapshot status /opt/lab-backup/etcd-snap.db -w table
```

## 2) 복구

```bash
etcdutl snapshot restore /opt/lab-backup/etcd-snap.db --data-dir /var/lib/etcd-restore
# (구버전) ETCDCTL_API=3 etcdctl snapshot restore ... --data-dir ...

vi /etc/kubernetes/manifests/etcd.yaml
#   volumes:
#   - hostPath:
#       path: /var/lib/etcd-restore      ← etcd-data 볼륨의 hostPath만 변경
#     name: etcd-data
# (컨테이너 안 --data-dir 와 mountPath 는 /var/lib/etcd 그대로 둬도 된다)

# kubelet 이 static pod 를 재생성할 때까지 대기 (1~2분)
watch crictl ps                       # etcd, kube-apiserver 재시작 확인
kubectl -n lab-etcd get cm precious
```

## 함정

- `--endpoints`를 빼면 기본 `127.0.0.1:2379`지만 TLS 인자는 필수.
- hostPath 만 바꾸면 되는데 `--data-dir`까지 바꾸고 mountPath를 안 바꿔 꼬이는 경우가 많다.
- 복구 직후 apiserver가 잠시 503 → 기다린다. 오래 걸리면 `crictl logs <etcd 컨테이너>`.
- 데이터 디렉터리 소유자/SELinux 라벨: 원래 `/var/lib/etcd`와 같은지 `ls -ldZ`로 비교.
