# pv-pvc-static

- 주제: kubernetes, storage
- 종류: 구성
- 대상: kubectl + Pod가 뜰 노드 1대
- 관련 시험: CKA
- 제한 시간: 10분

```bash
./setup.sh
```

## 요구사항

1. PersistentVolume `lab-pv`: 용량 1Gi, accessMode `ReadWriteOnce`, reclaim policy `Retain`, storageClassName `manual`, hostPath `/mnt/lab-pv`.
2. 네임스페이스 `lab-st`에 PVC `lab-pvc`: 500Mi 요청, `ReadWriteOnce`, storageClassName `manual`. `lab-pv`에 바인딩되어야 한다.
3. Pod `writer`(`busybox:1.36`): `lab-pvc`를 `/data`에 마운트하고 `/data/hello.txt`에 `hello-pv`를 쓴 뒤 계속 실행된다.
4. Pod `writer`를 지워도 PV의 데이터는 남는다 (reclaim policy로 보장된다는 것을 설명할 수 있을 것).
