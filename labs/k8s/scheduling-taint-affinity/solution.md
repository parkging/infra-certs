# 풀이: scheduling-taint-affinity

```bash
N=<대상 노드>
k label node $N disktype=ssd
k taint node $N dedicated=batch:NoSchedule
```

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: batch-job
  namespace: lab-sched
spec:
  affinity:
    nodeAffinity:
      requiredDuringSchedulingIgnoredDuringExecution:
        nodeSelectorTerms:
        - matchExpressions:
          - key: disktype
            operator: In
            values: [ssd]
  tolerations:
  - key: dedicated
    operator: Equal
    value: batch
    effect: NoSchedule
  containers:
  - name: c
    image: busybox:1.36
    command: ["sleep", "1d"]
    resources:
      requests: {cpu: 100m, memory: 64Mi}
      limits: {memory: 128Mi}
```

```bash
k -n lab-sched run normal --image=busybox:1.36 -- sleep 1d
k -n lab-sched get po -o wide
k -n lab-sched get po batch-job -o jsonpath='{.status.qosClass}'   # Burstable

# 정리
k taint node $N dedicated=batch:NoSchedule-
k label node $N disktype-
k delete ns lab-sched
```

## 포인트

- **toleration은 "들어갈 수 있다"일 뿐 "그리로 간다"가 아니다.** 특정 노드로 보내려면 affinity/nodeSelector를 함께 쓴다. 전용 노드 패턴 = taint + toleration + affinity.
- QoS: requests=limits(cpu·memory 모두) → Guaranteed, 일부만 → Burstable, 없음 → BestEffort.
- `kubectl explain pod.spec.affinity.nodeAffinity --recursive`로 필드 구조를 확인하면 YAML 들여쓰기 실수를 줄인다.
- Pending이면 `describe`의 Events: `0/3 nodes are available: 1 node(s) had untolerated taint, 2 node(s) didn't match Pod's node affinity`.
