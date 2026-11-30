# 풀이: kubelet-down

```bash
# 컨트롤 플레인에서
kubectl get nodes                       # NotReady
kubectl describe node <node>            # Kubelet stopped posting node status

# 노드에서
systemctl status kubelet                # inactive (dead), disabled
systemctl enable --now kubelet
systemctl status kubelet                # activating (auto-restart) → 계속 실패
journalctl -u kubelet -n 30 --no-pager
#   unable to load client CA file /etc/kubernetes/pki/ca.cert: no such file
ls /etc/kubernetes/pki/                 # ca.crt
vi /var/lib/kubelet/config.yaml         # clientCAFile: /etc/kubernetes/pki/ca.crt
systemctl restart kubelet
```

## kubelet 설정이 흩어진 곳

| 파일 | 내용 |
|---|---|
| `/usr/lib/systemd/system/kubelet.service` | 기본 unit |
| `/usr/lib/systemd/system/kubelet.service.d/10-kubeadm.conf` | kubeadm drop-in, 아래 파일들을 읽게 함 |
| `/var/lib/kubelet/config.yaml` | KubeletConfiguration (cgroupDriver, clientCAFile, staticPodPath ...) |
| `/var/lib/kubelet/kubeadm-flags.env` | 런타임 엔드포인트 등 플래그 |
| `/etc/kubernetes/kubelet.conf` | apiserver 접속 kubeconfig |
| `/etc/sysconfig/kubelet` | 사용자 추가 인자 (`KUBELET_EXTRA_ARGS`) |

`systemctl cat kubelet`으로 실제 조합을 한 번에 본다.

## 자주 나오는 원인

- 설정 파일 경로/오타, swap 켜짐, containerd 중지(`systemctl status containerd`), cgroup driver 불일치, 인증서 만료(`openssl x509 -enddate -noout -in /var/lib/kubelet/pki/kubelet-client-current.pem`).
