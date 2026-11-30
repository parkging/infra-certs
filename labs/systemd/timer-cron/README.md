# timer-cron

- 주제: systemd
- 종류: 구성
- 대상: RHEL 10 계열 VM 1대
- 관련 시험: EX200
- 제한 시간: 15분

```bash
sudo ./setup.sh   # /usr/local/bin/lab-report 스크립트와 사용자 alice2 준비
```

## 요구사항

1. systemd 서비스 `lab-report.service`를 만든다. `/usr/local/bin/lab-report`를 한 번 실행하고 끝나는 서비스다.
2. 타이머 `lab-report.timer`로 이 서비스를 **매시 정각부터 10분 간격**(00, 10, 20 … 50분)으로 실행한다. 꺼져 있던 동안 놓친 실행은 부팅 후 따라잡는다.
3. 타이머는 부팅 시 자동 시작되고 지금도 활성 상태다.
4. 사용자 `alice2`의 crontab: **평일(월–금) 14:23**에 `logger "lab-cron"` 실행.
5. 지금 당장 `lab-report.service`를 한 번 실행해 `/var/log/lab-report.log`에 기록이 남게 한다.
