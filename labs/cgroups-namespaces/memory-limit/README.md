# memory-limit

- 주제: cgroups-namespaces, systemd
- 종류: 구성
- 대상: RHEL 10 계열 VM 1대 (메모리 2 GiB 이상)
- 관련 시험: EX442 (EX342 일부)
- 제한 시간: 15분

## 시나리오

배치 작업 `lab-hog.service`가 메모리와 CPU를 계속 먹어서 같은 서버의 다른 서비스가 느려진다.
작업 자체를 죽이지 말고 자원을 제한해야 한다.

```bash
sudo ./setup.sh
systemd-cgtop      # 상황 관찰
```

## 요구사항

1. 사용자 정의 slice `lab-batch.slice`를 만들고 `lab-hog.service`를 그 안에서 실행한다.
2. `lab-batch.slice` 전체에 `CPUQuota=30%`, `MemoryMax=300M`을 건다.
3. `lab-hog.service` 자체에는 `MemoryHigh=200M`을 건다.
4. 위 설정은 재부팅 후에도 유지된다. 패키지·서비스 원본 unit 파일(`/etc/systemd/system/lab-hog.service`)은 **수정하지 말고** drop-in 또는 `set-property`로.
5. 서비스는 계속 실행 중이어야 한다.
