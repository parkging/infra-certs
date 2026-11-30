# 풀이: timer-cron

```ini
# /etc/systemd/system/lab-report.service
[Unit]
Description=Lab report

[Service]
Type=oneshot
ExecStart=/usr/local/bin/lab-report
```

```ini
# /etc/systemd/system/lab-report.timer
[Unit]
Description=Run lab-report every 10 minutes

[Timer]
OnCalendar=*:0/10
Persistent=true

[Install]
WantedBy=timers.target
```

```bash
systemd-analyze calendar '*:0/10' --iterations=3   # 먼저 표현식 검증
systemctl daemon-reload
systemctl enable --now lab-report.timer
systemctl start lab-report.service                 # 지금 한 번
systemctl list-timers lab-report.timer

crontab -e -u alice2
# 23 14 * * 1-5 logger "lab-cron"
crontab -l -u alice2
```

## 포인트

- 서비스 쪽에는 `[Install]`이 필요 없다. 타이머만 enable.
- `OnCalendar=*:0/10` = `*-*-* *:00/10:00`. `OnUnitActiveSec=10min`은 "마지막 실행 10분 후"라서 정각 정렬이 안 된다.
- cron 필드: 분 시 일 월 요일. 요일 0과 7은 일요일.
- 일회성 예약은 `at`: `echo 'logger hi' | at now + 5 minutes`, `atq`, `atrm`.
