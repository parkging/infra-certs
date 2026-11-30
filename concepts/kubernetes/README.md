# Kubernetes (CKA 관점)

## 핵심 모델

```
                 ┌──────────── control plane 노드 ────────────┐
kubectl ──TLS──► │ kube-apiserver ◄──► etcd                   │
                 │    ▲   ▲   ▲                               │
                 │    │   │   └─ kube-scheduler   (Pod → 노드 결정)
                 │    │   └───── kube-controller-manager (원하는 상태로 수렴)
                 └────┼───────────────────────────────────────┘
                      │ watch
          ┌───────────┴─── worker 노드 ───────────────────┐
          │ kubelet ──CRI──► containerd ──► runc ─► 컨테이너
          │    ├─ CNI 플러그인 (Pod 네트워크)            │
          │    └─ CSI 노드 플러그인 (볼륨 마운트)        │
          │ kube-proxy (Service → nftables/iptables/IPVS) │
          └──────────────────────────────────────────────┘
```

- **모든 것은 apiserver를 통한다.** 컨트롤러는 원하는 상태(spec)와 실제 상태(status)를 비교해 수렴시키는 루프다.
- kubeadm 클러스터에서 컨트롤 플레인 구성요소는 **static pod**: `/etc/kubernetes/manifests/*.yaml`을 kubelet이 직접 띄운다. 파일을 고치면 kubelet이 재생성한다.
- 인증서와 kubeconfig: `/etc/kubernetes/pki/`, `/etc/kubernetes/{admin,kubelet,controller-manager,scheduler}.conf`.

## 도메인별 정리

### 클러스터 설치·수명주기 (25%)

```bash
# 사전 준비 (모든 노드) → concepts/{boot,networking,kernel-tuning}
swapoff -a                                    # fstab에서도 제거
modprobe overlay br_netfilter                 # /etc/modules-load.d/k8s.conf
sysctl net.ipv4.ip_forward=1 net.bridge.bridge-nf-call-iptables=1
# containerd: SystemdCgroup = true

kubeadm init --pod-network-cidr=10.244.0.0/16 --kubernetes-version v1.xx.y
kubeadm token create --print-join-command
kubeadm join ...

# 업그레이드 (컨트롤 플레인 → 워커 순, 마이너 한 단계씩)
#  CP:  dnf로 kubeadm 올림 → kubeadm upgrade plan → kubeadm upgrade apply v1.xx.y
#       → kubectl drain → kubelet,kubectl 올림 → systemctl restart kubelet → uncordon
#  워커: kubeadm upgrade node → 위와 같이 drain/kubelet/uncordon

kubeadm certs check-expiration
kubeadm certs renew all
```

**etcd 백업·복구**

```bash
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /backup/etcd.db

etcdutl snapshot restore /backup/etcd.db --data-dir /var/lib/etcd-restore
# /etc/kubernetes/manifests/etcd.yaml 의 hostPath(etcd-data)를 /var/lib/etcd-restore 로 변경
```

**RBAC**

```bash
k create role pod-reader --verb=get,list,watch --resource=pods -n dev
k create rolebinding rb --role=pod-reader --user=jane -n dev
k create clusterrole ... ; k create clusterrolebinding ...
k create sa app -n dev
k auth can-i list pods -n dev --as=jane
k auth can-i '*' '*' --as=system:serviceaccount:dev:app
```

**Helm / Kustomize / CRD**

```bash
helm repo add <name> <url> && helm repo update
helm install <rel> <chart> -n <ns> --create-namespace --set key=val
helm upgrade / rollback / uninstall / list -A
helm template ... | less          # 렌더링만

k apply -k overlays/prod/         # Kustomize
k kustomize overlays/prod/

k get crd; k explain <kind>.spec
```

### 워크로드·스케줄링 (15%)

| 주제 | 핵심 |
|---|---|
| 롤아웃 | `k set image deploy/x c=img:v2`, `k rollout status/history/undo deploy/x --to-revision=N` |
| ConfigMap/Secret | `k create cm x --from-literal=a=b --from-file=f`, env(`envFrom`)·볼륨으로 주입 |
| HPA | `k autoscale deploy x --min=2 --max=5 --cpu-percent=70` (requests 필수, metrics-server 필수) |
| 자가 치유 | liveness/readiness/startup probe, replicas, PodDisruptionBudget |
| 리소스 | requests(스케줄링 기준) vs limits(cgroup 상한) → [cgroups](../cgroups-namespaces/README.md) |
| 노드 선택 | `nodeSelector`, `affinity.nodeAffinity`, `podAntiAffinity`, `taints`/`tolerations`, `priorityClassName` |
| 노드 관리 | `k cordon/drain --ignore-daemonsets --delete-emptydir-data/uncordon` |

### 서비스·네트워킹 (20%)

| 주제 | 핵심 |
|---|---|
| Service | `k expose deploy x --port=80 --target-port=8080 --type=NodePort`. selector ↔ Pod label 일치가 생명. `k get endpointslices` |
| DNS | `<svc>.<ns>.svc.cluster.local`, Pod 안에서 `nslookup` |
| NetworkPolicy | 선택된 Pod는 명시된 것만 허용(default deny). ingress/egress, podSelector/namespaceSelector/ipBlock. egress 막을 때 DNS(53) 허용 잊지 말기 |
| Ingress | `ingressClassName`, path/pathType, backend service |
| Gateway API | GatewayClass → Gateway(리스너) → HTTPRoute(parentRefs, rules, backendRefs) |
| CNI | `/etc/cni/net.d/`, `/opt/cni/bin/` |

### 스토리지 (10%)

- PV(클러스터 자원) ↔ PVC(요청) 바인딩 조건: storageClassName, accessModes, 용량.
- accessModes: RWO, ROX, RWX, RWOP.
- reclaimPolicy: Retain / Delete.
- StorageClass + `volumeBindingMode: WaitForFirstConsumer`, `allowVolumeExpansion`.
- 기본 StorageClass: 어노테이션 `storageclass.kubernetes.io/is-default-class: "true"`.

### 트러블슈팅 (30%)

| 대상 | 순서 |
|---|---|
| Pod Pending | `k describe pod` Events → 리소스 부족, taint, PVC 미바인딩, nodeSelector |
| CrashLoopBackOff | `k logs --previous`, command/args, probe, ConfigMap 키 |
| ImagePullBackOff | 이미지 이름·태그, imagePullSecrets |
| Service 안 됨 | `k get endpointslices` 비어 있음 → selector/label, targetPort, NetworkPolicy |
| 노드 NotReady | 노드에서 `systemctl status kubelet`, `journalctl -u kubelet`, containerd, CNI, 인증서, 디스크 → [systemd](../systemd/README.md) |
| apiserver 다운 | `crictl ps -a \| grep apiserver`, `crictl logs`, `/var/log/pods/`, manifest 오타·인증서 경로 |
| 리소스 사용 | `k top node`, `k top pod --sort-by=memory -A` |

## 자주 망가지는 지점

- static pod manifest YAML 오타 → 해당 구성요소가 조용히 사라짐. `crictl ps -a`로 확인.
- kubelet config(`/var/lib/kubelet/config.yaml`) 오타, `--kubeconfig` 경로, CA 파일 경로.
- 인증서 만료 (kubeadm 기본 1년).
- etcd 복구 후 data-dir 경로를 manifest에 반영하지 않음.
- swap이 재부팅 후 다시 켜짐.

## 관련 실습

- [k8s/etcd-backup-restore](../../labs/k8s/etcd-backup-restore/README.md)
- [k8s/kubelet-down](../../labs/k8s/kubelet-down/README.md)
- [k8s/networkpolicy-default-deny](../../labs/k8s/networkpolicy-default-deny/README.md)
- [k8s/rbac-serviceaccount](../../labs/k8s/rbac-serviceaccount/README.md)
- [k8s/apiserver-broken](../../labs/k8s/apiserver-broken/README.md)
- [k8s/pv-pvc-static](../../labs/k8s/pv-pvc-static/README.md)
- [k8s/scheduling-taint-affinity](../../labs/k8s/scheduling-taint-affinity/README.md)
