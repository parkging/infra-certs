# 풀이: tuned-custom-profile

```bash
# 경로 확인 (RHEL 10: /etc/tuned/profiles/<name>/, 구버전: /etc/tuned/<name>/)
man tuned-profiles | grep -A3 -i location
mkdir -p /etc/tuned/profiles/lab-db
cat > /etc/tuned/profiles/lab-db/tuned.conf <<'X'
[main]
summary=Lab DB profile
include=throughput-performance

[sysctl]
vm.swappiness=10
vm.dirty_background_ratio=5
vm.dirty_ratio=20

[vm]
transparent_hugepages=never
X
tuned-adm list | grep lab-db
tuned-adm profile lab-db
tuned-adm active
tuned-adm verify
```

## 배운 점

- 상속한 프로파일의 원본은 `/usr/lib/tuned/profiles/throughput-performance/tuned.conf` (구버전은 `/usr/lib/tuned/...`). 무엇을 덮어쓰는지 먼저 읽기.
- `[vm] transparent_hugepages=never` 는 버전에 따라 부트 인자로 적용될 수 있다. 런타임에 바로 안 바뀌면 `tuned-adm verify` 출력과 `/proc/cmdline`을 보고 재부팅 필요 여부 판단.
- tuned가 활성이면 sysctl.d의 같은 키와 경쟁한다. 한 곳에서만 관리.
