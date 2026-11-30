# CKA 치트시트

## 시험 시작 직후

```bash
alias k=kubectl                          # 시험 환경에 이미 있을 수 있음
export do="--dry-run=client -o yaml"     # k create deploy x --image=nginx $do > x.yaml
export now="--force --grace-period=0"    # k delete pod x $now
source <(kubectl completion bash); complete -o default -F __start_kubectl k
```

```vim
" ~/.vimrc
set ts=2 sw=2 et ai
```

- 문제마다 **컨텍스트 전환 명령**이 주어진다. 복사해서 먼저 실행.
- 노드 작업은 `ssh <node>` → `sudo -i`, 끝나면 반드시 `exit`로 돌아오기.
- 배점 높은데 막히면 표시하고 넘어간다.

## 생성 단축

```bash
k run nginx --image=nginx --port=80 $do
k create deploy web --image=nginx --replicas=3 $do
k expose deploy web --port=80 --target-port=8080 --type=NodePort $do
k create cm app --from-literal=K=V --from-file=app.conf $do
k create secret generic db --from-literal=pw=x $do
k create sa app -n dev
k create role r --verb=get,list --resource=pods -n dev
k create rolebinding rb --role=r --serviceaccount=dev:app -n dev
k create clusterrole cr --verb=list --resource=nodes
k create job j --image=busybox -- sh -c 'echo hi'
k create cronjob cj --image=busybox --schedule="*/5 * * * *" -- date
k create ingress ing --rule="host/path=svc:80"
k autoscale deploy web --min=2 --max=5 --cpu-percent=70
k create pdb pdb --selector=app=web --min-available=1
```

## 조회·디버그

```bash
k get po -A -o wide --show-labels
k get events -A --sort-by=.lastTimestamp | tail
k describe po x | sed -n '/Events/,$p'
k logs x -c c --previous
k exec -it x -- sh
k run tmp --rm -it --image=busybox:1.36 --restart=Never -- sh   # 네트워크 확인용
k get po -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.spec.nodeName}{"\n"}{end}'
k explain pod.spec.containers.securityContext --recursive | less
k auth can-i create deploy --as=system:serviceaccount:dev:app -n dev
k top node; k top po -A --sort-by=memory
```

## 노드

```bash
systemctl status kubelet containerd
journalctl -u kubelet -n 50 --no-pager
crictl ps -a; crictl logs <id>; crictl pods
ls /etc/kubernetes/manifests/          # static pod
cat /var/lib/kubelet/config.yaml
kubeadm certs check-expiration
```

## 공식 문서 위치 (시험 중 검색어)

| 작업 | kubernetes.io 검색어 |
|---|---|
| etcd 백업/복구 | "Operating etcd clusters for Kubernetes" |
| kubeadm 업그레이드 | "Upgrading kubeadm clusters" |
| kubeadm 설치 | "Installing kubeadm", "Creating a cluster with kubeadm" |
| 컨테이너 런타임 준비 (sysctl, 모듈) | "Container Runtimes" |
| NetworkPolicy 예제 | "Network Policies" |
| Gateway API | "Gateway API" (+ gateway-api.sigs.k8s.io) |
| Ingress 예제 | "Ingress" |
| PV/PVC/StorageClass | "Persistent Volumes", "Configure a Pod to Use a PersistentVolume" |
| RBAC | "Using RBAC Authorization" |
| probe | "Configure Liveness, Readiness and Startup Probes" |
| affinity / taint | "Assigning Pods to Nodes", "Taints and Tolerations" |
| HPA | "HorizontalPodAutoscaler Walkthrough" |
| Helm | helm.sh/docs |
| Kustomize | "Declarative Management of Kubernetes Objects Using Kustomize" |
| 인증서 | "Certificate Management with kubeadm" |
| CRD | "Extend the Kubernetes API with CustomResourceDefinitions" |
