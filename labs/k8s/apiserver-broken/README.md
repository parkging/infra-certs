# apiserver-broken

- 주제: kubernetes, systemd
- 종류: 트러블슈팅
- 대상: kubeadm 클러스터의 **control-plane 노드** (단일 CP 권장, root)
- 관련 시험: CKA
- 제한 시간: 15분

```bash
sudo ./setup.sh   # 원본 manifest 백업 (/root/.lab-apiserver/ — 정말 막혔을 때만)
sudo ./break.sh
```

## 시나리오

누군가 kube-apiserver 설정을 "정리"한 뒤로 `kubectl`이 전혀 동작하지 않는다.

```
The connection to the server <ip>:6443 was refused - did you specify the right host or port?
```

## 요구사항

- `kubectl get nodes`가 정상 동작한다.
- 백업 파일을 그대로 복사해 덮어쓰지 말고, 원인을 찾아 해당 줄만 고친다.
- `/etc/kubernetes/manifests/` 안에 manifest 외의 파일(백업 등)을 남기지 않는다.
