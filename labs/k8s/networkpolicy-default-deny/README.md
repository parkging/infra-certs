# networkpolicy-default-deny

- 주제: kubernetes, networking
- 종류: 구성
- 대상: kubectl 이 되는 아무 곳. **NetworkPolicy 를 지원하는 CNI** (Calico, Cilium 등) 필요
- 관련 시험: CKA
- 제한 시간: 10분

```bash
./setup.sh    # 네임스페이스 lab-np 에 web(nginx) + Service, client-front, client-other 생성
```

`KUBECONFIG`가 설정돼 있으면 그것을, 없으면 `/etc/kubernetes/admin.conf`를 쓴다.

## 요구사항

네임스페이스 `lab-np`에서:

1. 모든 Pod로 들어오는 트래픽을 기본 차단하는 정책 `default-deny-ingress`를 만든다.
2. 정책 `allow-front-to-web`: 라벨 `role=frontend`인 Pod**만** `app=web` Pod의 **TCP 80**에 접근할 수 있게 한다.
3. 결과: `client-front` → `web` 성공, `client-other` → `web` 실패.
