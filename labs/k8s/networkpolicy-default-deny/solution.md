# 풀이: networkpolicy-default-deny

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-ingress
  namespace: lab-np
spec:
  podSelector: {}
  policyTypes: [Ingress]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-front-to-web
  namespace: lab-np
spec:
  podSelector:
    matchLabels:
      app: web
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels:
          role: frontend
    ports:
    - protocol: TCP
      port: 80
```

```bash
kubectl apply -f np.yaml
kubectl -n lab-np exec client-front -- wget -qO- -T 3 http://web | head -3
kubectl -n lab-np exec client-other -- wget -qO- -T 3 http://web   # timeout
```

## 함정

- `from:` 아래 `podSelector`와 `namespaceSelector`를 **한 항목**에 쓰면 AND, **두 항목**(`-` 두 개)으로 쓰면 OR.
- `podSelector: {}` 는 "전부", `podSelector` 를 아예 생략한 `from` 은 의미가 다르다.
- egress 까지 막는 정책이면 DNS(UDP/TCP 53, kube-system의 CoreDNS)를 따로 허용해야 Service 이름 해석이 된다.
- CNI 가 NetworkPolicy 를 지원하지 않으면(예: 기본 flannel) 정책이 만들어져도 아무 효과가 없다.
