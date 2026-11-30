# 풀이: httpd-custom-docroot

## 진단 과정

```bash
systemctl status httpd          # 1) 서비스가 아예 안 떠 있음 → 포트 바인딩 실패
journalctl -u httpd -n 20       #    "Permission denied: AH00072: make_sock: could not bind to address [::]:8088"
ausearch -m AVC -ts recent      # 2) name_bind 거부 (tcp/8088) 와, 뜬 뒤엔 getattr/read 거부 (var_t)
ls -Z /srv/web                  # 3) var_t 라벨 확인
semanage fcontext -l | grep srv/web
```

## 원인

1. 8088/tcp가 `http_port_t`가 아니라 httpd(`httpd_t`)가 bind 불가
2. `/srv/web`의 영구 규칙과 실제 라벨이 `var_t` → httpd가 읽기 불가
3. httpd 서비스 disable

## 복구

```bash
semanage port -a -t http_port_t -p tcp 8088
semanage fcontext -m -t httpd_sys_content_t '/srv/web(/.*)?'   # 기존 규칙 수정은 -m
restorecon -Rv /srv/web
systemctl enable --now httpd
```

## 배운 점

- `chcon`은 relabel 시 사라진다. 영구화는 `semanage fcontext` + `restorecon`.
- 규칙이 이미 있으면 `-a`는 실패한다. `-m`(수정)이나 `-d` 후 `-a`.
- 서비스가 아예 안 뜨면 파일 라벨보다 포트(name_bind)를 먼저 의심.

## K8s 노드에서는

- RHEL 계열 노드에서 hostPath 볼륨이 Permission denied → 컨테이너 프로세스 타입 `container_t`가 읽을 수 있는 라벨(`container_file_t`)인지 확인. Pod `securityContext.seLinuxOptions`, CSI의 SELinux mount 옵션과 연결된다.
