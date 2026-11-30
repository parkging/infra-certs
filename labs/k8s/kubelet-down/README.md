# kubelet-down

- 주제: kubernetes, systemd
- 종류: 트러블슈팅
- 대상: kubeadm 클러스터의 **worker 노드** (노드에서 root로 실행)
- 관련 시험: CKA
- 제한 시간: 10분

## 시나리오

워커 노드 하나가 `NotReady`가 됐다. 노드에 SSH로 들어왔다.

```bash
sudo ./setup.sh     # 노드 정상 여부 확인, 원본 백업
sudo ./break.sh
```

## 요구사항

- 이 노드의 kubelet이 실행 중이고 부팅 시 자동 시작된다.
- 노드가 `Ready`로 돌아온다.
- 원본 백업(`/root/.lab-kubelet/`)은 정말 막혔을 때만 쓴다.
