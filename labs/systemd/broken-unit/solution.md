# 풀이: broken-unit

## 진단 → 복구 (하나씩)

```bash
systemctl status lab-agent
# 1) status=217/USER  → User=lab-agent 는 없는 사용자
systemctl cat lab-agent ; id lab-agent ; id labagent
sed -i 's/^User=lab-agent/User=labagent/' /etc/systemd/system/lab-agent.service
systemctl daemon-reload && systemctl restart lab-agent

# 2) status=203/EXEC → 실행 권한 없음
ls -l /usr/local/bin/lab-agent
chmod 755 /usr/local/bin/lab-agent
systemctl restart lab-agent

# 3) 실행은 되는데 heartbeat가 안 바뀜
journalctl -u lab-agent -n 5      # Permission denied
ls -ld /var/lib/lab-agent
chown labagent:labagent /var/lib/lab-agent

# 4) enable 시 "The unit files have no installation config"
cat >> /etc/systemd/system/lab-agent.service <<'X'

[Install]
WantedBy=multi-user.target
X
systemctl daemon-reload && systemctl enable --now lab-agent
```

## 배운 점

| 종료 코드 | 의미 |
|---|---|
| 203/EXEC | ExecStart 실행 불가 (경로, 권한, SELinux 라벨, shebang) |
| 217/USER | User=/Group= 확인 실패 |
| 200/CHDIR | WorkingDirectory 없음 |
| 226/NAMESPACE | ProtectSystem/ReadWritePaths 등 경로 문제 |

- `[Install]`이 없으면 enable할 수 없다(static).
- 프로세스가 떠 있다고 정상이 아니다. 결과물(heartbeat)까지 확인.
