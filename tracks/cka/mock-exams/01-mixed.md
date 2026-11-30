# CKA 모의 01 (직접 작성, 60분 목표)

각 문제는 실습 클러스터에서 수행. 채점이 가능한 것은 연결된 lab의 verify.sh를 쓴다.

1. **(7%)** 네임스페이스 `mock1`에 Deployment `api`(image `nginx:1.27`, replicas 3)를 만들고, 이미지를 `nginx:1.28`로 롤링 업데이트한 뒤 이전 리비전으로 롤백하라. 롤아웃 이력에 변경 사유가 남게 하라.
2. **(6%)** ServiceAccount `mock1/reader`가 `mock1`의 Pod와 Deployment를 get/list/watch만 할 수 있게 하라. `kubectl auth can-i`로 증명하라.
3. **(8%)** etcd 스냅샷을 `/opt/mock/etcd.db`에 저장하라. → [lab](../../../labs/k8s/etcd-backup-restore/README.md)
4. **(5%)** 노드 `w1`을 유지보수 모드로 전환해 모든 Pod를 옮기고(DaemonSet 제외), 작업 후 다시 스케줄 가능하게 하라.
5. **(7%)** `mock1`에 PVC `data`(1Gi, RWO, 기본 StorageClass)를 만들고 Pod `writer`가 `/data`에 마운트해 파일을 쓰게 하라.
6. **(7%)** `mock1`의 `api` Pod에는 라벨 `access=true`인 Pod만 80 포트로 접근 가능하게 하라. → [lab](../../../labs/k8s/networkpolicy-default-deny/README.md)
7. **(8%)** 워커 노드 하나가 NotReady다. 고쳐라. → [lab](../../../labs/k8s/kubelet-down/README.md)
8. **(6%)** Pod `cpu-burst`가 `disktype=ssd` 라벨이 있는 노드에만 뜨게 하고, `dedicated=batch:NoSchedule` taint를 견디게 하라.
9. **(6%)** `api`를 위한 HPA(최소 2, 최대 6, CPU 60%)를 만들어라. 필요한 전제를 확인하라.
10. **(7%)** Gateway API로 `api.mock.local/` 요청을 Service `api:80`으로 보내는 HTTPRoute를 만들어라 (GatewayClass는 클러스터에 있는 것 사용).
11. **(6%)** Helm 차트 리포 하나를 추가하고, 차트를 `mock-helm` 네임스페이스에 `--set`으로 replica 수를 바꿔 설치하라. 그 뒤 업그레이드·롤백하라.
12. **(6%)** 클러스터에서 메모리를 가장 많이 쓰는 Pod의 이름을 `/opt/mock/top-pod.txt`에 써라.
