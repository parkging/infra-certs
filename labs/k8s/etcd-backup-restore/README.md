# etcd-backup-restore

- 주제: kubernetes
- 종류: 구성 + 복구
- 대상: kubeadm 클러스터의 **control-plane 노드** (stacked etcd, 단일 CP 권장)
- 관련 시험: CKA
- 제한 시간: 15분

> etcd를 복구하면 스냅샷 이후의 클러스터 변경이 **모두** 사라진다. 실습 전용 클러스터에서만.

## 진행

```bash
sudo ./setup.sh     # lab-etcd 네임스페이스와 ConfigMap 'precious' 생성
#  → 과제 1 수행
sudo ./break.sh     # lab-etcd 네임스페이스 삭제 (사고 재현)
#  → 과제 2 수행
sudo ./verify.sh
```

## 과제

1. etcd 스냅샷을 `/opt/lab-backup/etcd-snap.db`에 저장한다. 인증서는 `/etc/kubernetes/pki/etcd/` 아래 것을 쓴다.
2. 사고 후, 그 스냅샷으로 etcd를 `/var/lib/etcd-restore` 데이터 디렉터리에 복구하고 클러스터가 그 디렉터리를 쓰도록 바꾼다. `lab-etcd/precious` ConfigMap이 돌아와야 한다.
