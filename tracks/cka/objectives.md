# CKA 출제 범위

> 기준: CNCF CKA Curriculum (2025-02 개편, Kubernetes v1.3x). 확인일: ____ (응시 전 curriculum 리포의 최신 PDF로 대조)
> 원문: https://github.com/cncf/curriculum
> 시험 중 참고 가능 문서: kubernetes.io/docs, kubernetes.io/blog, helm.sh/docs 등 공식 문서

체크: `[ ]` 미학습 · `[~]` 학습 중 · `[x]` 실습까지 완료

## Cluster Architecture, Installation & Configuration — 25%

- [ ] RBAC 관리 → [concepts/kubernetes](../../concepts/kubernetes/README.md)
  - 실습: [labs/k8s/rbac-serviceaccount](../../labs/k8s/rbac-serviceaccount/README.md)
- [ ] 클러스터 설치를 위한 하부 인프라 준비 (커널 모듈, sysctl, 컨테이너 런타임, swap)
- [ ] kubeadm으로 클러스터 생성·관리
- [ ] 클러스터 수명주기 관리 (업그레이드, 노드 추가/제거, etcd 백업/복구)
  - 실습: [labs/k8s/etcd-backup-restore](../../labs/k8s/etcd-backup-restore/README.md)
- [ ] 고가용성 컨트롤 플레인 구성
- [ ] Helm과 Kustomize로 클러스터 구성요소 설치
- [ ] 확장 인터페이스 이해 (CNI, CSI, CRI)
- [ ] CRD 이해, Operator 설치·구성

## Workloads & Scheduling — 15%

- [ ] Deployment 롤링 업데이트와 롤백
- [ ] ConfigMap, Secret으로 애플리케이션 구성
- [ ] 워크로드 오토스케일링 (HPA)
- [ ] 자가 치유 배포를 위한 기본 요소 (probe, replica, PDB 등)
- [ ] Pod admission과 스케줄링 (requests/limits, node affinity, taint/toleration, priority)
  - 실습: [labs/k8s/scheduling-taint-affinity](../../labs/k8s/scheduling-taint-affinity/README.md)

## Services & Networking — 20%

- [ ] Pod 간 통신 이해 → [concepts/networking](../../concepts/networking/README.md)
- [ ] NetworkPolicy 정의·적용
  - 실습: [labs/k8s/networkpolicy-default-deny](../../labs/k8s/networkpolicy-default-deny/README.md)
- [ ] ClusterIP, NodePort, LoadBalancer 서비스와 EndpointSlice
- [ ] Gateway API로 Ingress 트래픽 관리
- [ ] Ingress 컨트롤러와 Ingress 리소스
- [ ] CoreDNS 이해·사용

## Storage — 10%

- [ ] StorageClass와 동적 볼륨 프로비저닝 → [concepts/storage](../../concepts/storage/README.md)
- [ ] 볼륨 타입, access mode, reclaim policy
- [ ] PV, PVC 관리
  - 실습: [labs/k8s/pv-pvc-static](../../labs/k8s/pv-pvc-static/README.md)

## Troubleshooting — 30%

- [ ] 클러스터와 노드 트러블슈팅 → [concepts/systemd](../../concepts/systemd/README.md)
  - 실습: [labs/k8s/kubelet-down](../../labs/k8s/kubelet-down/README.md)
- [ ] 클러스터 구성요소 트러블슈팅 (static pod, kubelet, etcd, 인증서)
  - 실습: [labs/k8s/apiserver-broken](../../labs/k8s/apiserver-broken/README.md)
- [ ] 클러스터·애플리케이션 리소스 사용량 모니터링 (metrics-server, `kubectl top`)
- [ ] 컨테이너 출력 스트림 관리·분석 (`kubectl logs`, `crictl`, journald)
- [ ] 서비스와 네트워킹 트러블슈팅
