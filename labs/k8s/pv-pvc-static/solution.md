# 풀이: pv-pvc-static

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: lab-pv
spec:
  capacity:
    storage: 1Gi
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual
  hostPath:
    path: /mnt/lab-pv
    type: DirectoryOrCreate
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: lab-pvc
  namespace: lab-st
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: manual
  resources:
    requests:
      storage: 500Mi
---
apiVersion: v1
kind: Pod
metadata:
  name: writer
  namespace: lab-st
spec:
  containers:
  - name: c
    image: busybox:1.36
    command: ["sh", "-c", "echo hello-pv > /data/hello.txt && sleep 1d"]
    volumeMounts:
    - name: data
      mountPath: /data
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: lab-pvc
```

## 포인트

- PVC가 Pending이면 `k describe pvc`: storageClassName 불일치, accessMode 불일치, 용량 부족, 또는 기본 StorageClass가 끼어들어 동적 프로비저닝을 시도(`storageClassName`을 비우면 기본 SC가 적용된다. 정적 PV에 묶으려면 명시).
- PV는 네임스페이스가 없다. PVC는 있다.
- `Retain`: PVC를 지우면 PV는 `Released` 상태가 되고 데이터는 남는다. 다시 쓰려면 PV의 `claimRef`를 지워야 한다.
- hostPath PV는 Pod가 뜬 **노드**의 경로다. 다른 노드로 옮겨 가면 데이터가 안 보인다 (실습·단일 노드용).
