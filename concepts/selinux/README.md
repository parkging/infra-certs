# SELinux (타입 강제, 컨텍스트, boolean, 포트 라벨, 거부 분석)

## 핵심 모델

모든 프로세스와 객체(파일, 포트, 소켓...)에 **컨텍스트** `user:role:type:level`이 붙는다. RHEL의 targeted 정책에서 실질적으로 보는 것은 **type**이다.

```
프로세스 httpd           → 도메인  httpd_t
파일 /var/www/html/x    → 타입    httpd_sys_content_t
포트 tcp/80             → 타입    http_port_t

정책 규칙:  allow httpd_t httpd_sys_content_t : file { read open getattr };
            allow httpd_t http_port_t : tcp_socket name_bind;
규칙이 없으면 → 거부 (AVC denial) → /var/log/audit/audit.log
```

- **DAC(rwx) 먼저, 그다음 SELinux**. 둘 다 통과해야 접근된다.
- 새 파일은 보통 **부모 디렉터리의 타입을 상속**한다. `mv`는 원래 라벨을 유지하고 `cp`는 새로 받는다 → `mv`가 흔한 사고 원인.
- 라벨의 "정답"은 정책 DB(`semanage fcontext -l`)에 있고, `restorecon`이 그 정답대로 실제 라벨을 되돌린다.
- **boolean**: 정책을 다시 쓰지 않고 켜고 끄는 스위치 (예: `httpd_can_network_connect`).

## 주요 명령·파일

| 목적 | 명령 |
|---|---|
| 모드 | `getenforce`, `setenforce 0/1` (일시), `/etc/selinux/config` (영구) |
| 상태 요약 | `sestatus` |
| 파일/프로세스/포트 컨텍스트 | `ls -Z`, `ps -eZ`, `ss -Z`, `id -Z` |
| 정책상 정답 라벨 | `matchpathcon /path`, `semanage fcontext -l \| grep /path` |
| 영구 라벨 규칙 추가 | `semanage fcontext -a -t httpd_sys_content_t '/srv/web(/.*)?'` |
| 기존 규칙 수정 / 삭제 | `semanage fcontext -m ...` / `-d` |
| 규칙대로 적용 | `restorecon -Rv /srv/web` |
| 임시 라벨 (relabel 시 사라짐) | `chcon -t ... /path` |
| 포트 라벨 | `semanage port -l \| grep http`, `semanage port -a -t http_port_t -p tcp 8088` |
| boolean | `getsebool -a \| grep httpd`, `setsebool -P httpd_can_network_connect on` |
| 거부 로그 | `ausearch -m AVC -ts recent`, `journalctl -t setroubleshoot` |
| 사람이 읽는 해설 | `sealert -a /var/log/audit/audit.log` (setroubleshoot-server) |
| 전체 relabel 예약 | `touch /.autorelabel` 후 재부팅 |
| 타입별 man | `dnf install selinux-policy-doc` → `man httpd_selinux` |

`semanage`는 `policycoreutils-python-utils` 패키지.

## 자주 망가지는 지점과 복구

### 진단 순서

1. `getenforce`가 Enforcing인가? → `setenforce 0`으로 **증상이 사라지는지만** 확인하고 바로 `setenforce 1`. (시험·실무에서 permissive로 두는 건 오답)
2. `ausearch -m AVC -ts recent` → `scontext`(누가), `tcontext`(무엇을), `tclass`, 거부된 권한 확인.
3. 원인 분류:

| AVC 내용 | 원인 | 해결 |
|---|---|---|
| `tcontext=...:var_t` 등 엉뚱한 파일 타입 | 라벨 틀림 | `semanage fcontext` + `restorecon` (이미 규칙이 맞다면 `restorecon`만) |
| `name_bind` on `tcp_socket`, 비표준 포트 | 포트 라벨 없음 | `semanage port -a` |
| `name_connect`, httpd가 DB/원격 접속 | boolean 꺼짐 | `setsebool -P httpd_can_network_connect(_db) on` |
| 홈 디렉터리 공개 (`user_home_t`) | boolean | `httpd_enable_homedirs` |
| 위로 다 안 맞음 | 정책 없음 | `audit2allow -M mymod` → 내용 검토 후 `semodule -i` (최후 수단) |

### 함정

- `semanage fcontext -a`는 규칙만 추가한다. **`restorecon`을 해야 실제 라벨이 바뀐다.**
- 정규식 경로는 따옴표로 감싼다: `'/srv/web(/.*)?'`
- 같은 경로 규칙이 이미 있으면 `-a`가 실패한다 → `-m`.
- `setsebool`에 `-P`가 없으면 재부팅 시 원복.
- root 비밀번호 복구 후 `/.autorelabel`을 빼먹으면 `/etc/shadow` 라벨이 틀어져 로그인 불가.
- dontaudit 규칙 때문에 로그가 안 남는 경우: `semodule -DB`로 잠시 끄고 재현, 끝나면 `semodule -B`.

## 튜닝 포인트

- 대규모 relabel 시간: `restorecon -T 0`(병렬), 필요한 경로만.
- AVC 캐시 통계: `/sys/fs/selinux/avc/cache_stats`

## K8s 노드에서는

- 컨테이너 프로세스 도메인은 `container_t`, 컨테이너가 쓰는 파일은 `container_file_t`.
- hostPath 볼륨이 Permission denied → 호스트 경로 라벨이 `container_file_t`인지. 대안: Pod `securityContext.seLinuxOptions`, 또는 CSI가 `-o context=` 마운트 옵션으로 처리(`SELinuxMount` 기능).
- containerd/CRI-O의 SELinux 활성 여부: containerd `enable_selinux = true`.
- `container-selinux` 패키지가 컨테이너 관련 정책을 제공한다.

## 관련 실습

- [selinux/httpd-custom-docroot](../../labs/selinux/httpd-custom-docroot/README.md)
