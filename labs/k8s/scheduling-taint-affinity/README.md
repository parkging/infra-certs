# scheduling-taint-affinity

- 주제: kubernetes
- 종류: 구성
- 대상: kubectl, 워커 노드 2대 이상
- 관련 시험: CKA
- 제한 시간: 15분

```bash
LAB_NODE=<워커 노드 이름> ./setup.sh   # 대상 노드를 지정. 지정하지 않으면 첫 번째 워커
```

## 요구사항

대상 노드를 `$LAB_NODE`라 하자 (setup 출력에 표시됨).

1. `$LAB_NODE`에 라벨 `disktype=ssd`를 붙이고, taint `dedicated=batch:NoSchedule`을 건다.
2. 네임스페이스 `lab-sched`에 Pod `batch-job`(`busybox:1.36`, `sleep 1d`):
   - **반드시** `disktype=ssd` 노드에만 스케줄된다 (node affinity, required)
   - 위 taint를 견딘다
   - requests: cpu `100m`, memory `64Mi` / limits: memory `128Mi`
3. 같은 네임스페이스에 Pod `normal`(`busybox:1.36`, `sleep 1d`, toleration 없음)을 만들고, 이 Pod가 `$LAB_NODE`가 **아닌** 노드에 뜨는 것을 확인한다.
4. `batch-job`의 QoS 클래스가 무엇인지 확인한다 (검증 항목에 있음).

실습이 끝나면 `solution.md`의 정리 명령으로 라벨·taint를 제거할 것.
