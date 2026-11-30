# broken-unit

- 주제: systemd
- 종류: 트러블슈팅
- 대상: RHEL 10 계열 VM 1대
- 관련 시험: EX200, EX342
- 제한 시간: 15분

## 시나리오

사내 헬스 체크 에이전트 `lab-agent.service`가 매일 아침 동작하지 않는다는 보고가 들어왔다.
에이전트는 5초마다 `/var/lib/lab-agent/heartbeat`에 현재 시각을 쓴다.

## 요구사항

- `lab-agent.service`가 실행 중이고, 부팅 시 자동 시작된다.
- 서비스는 `labagent` 사용자로 실행된다 (unit 파일의 의도 유지).
- heartbeat 파일이 계속 갱신된다.
- `/usr/lib/systemd/system/`의 패키지 경로를 건드리지 말고, 수정은 `/etc/systemd/system/` 쪽에서.

## 힌트

<details><summary>힌트 1</summary>

`systemctl status`의 `status=` 코드가 무엇을 뜻하는지.

</details>
<details><summary>힌트 2</summary>

문제가 하나가 아니다. 고칠 때마다 다시 `status`를 본다.

</details>
