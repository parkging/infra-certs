# 풀이: apiserver-broken

```bash
kubectl get nodes                          # connection refused
crictl ps -a | grep kube-apiserver         # Exited 반복 또는 아예 없음
crictl logs <container-id> 2>&1 | tail     # 컨테이너가 있으면 로그
ls /var/log/pods/ | grep apiserver         # 컨테이너가 금방 사라지면 여기 로그
tail /var/log/pods/kube-system_kube-apiserver-*/kube-apiserver/*.log
journalctl -u kubelet -n 50 | grep -i apiserver   # manifest 파싱 오류라면 kubelet 로그에

#   open /etc/kubernetes/pki/ca.cert: no such file or directory
#   (고친 뒤) dial tcp 127.0.0.1:2739: connect: connection refused

vi /etc/kubernetes/manifests/kube-apiserver.yaml
#   --client-ca-file=/etc/kubernetes/pki/ca.crt
#   --etcd-servers=https://127.0.0.1:2379
# 저장하면 kubelet이 static pod 를 다시 만든다 (수십 초)
watch crictl ps
```

## 포인트

- static pod는 `kubectl`로 고칠 수 없다. 노드의 파일을 직접 고친다.
- manifest 백업을 **같은 디렉터리**에 두면(`kube-apiserver.yaml.bak`) kubelet이 그것도 읽으려 해서 문제가 생길 수 있다. 백업은 다른 곳에.
- 에러 하나를 고치면 다음 에러가 보인다. 로그를 다시 본다.
- 포트: apiserver 6443, etcd client 2379 / peer 2380, kubelet 10250, scheduler 10259, controller-manager 10257.
