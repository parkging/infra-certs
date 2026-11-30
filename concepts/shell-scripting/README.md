# 셸 스크립트 (bash)

## 핵심 모델

bash는 한 줄을 다음 순서로 처리한다. 대부분의 버그는 이 순서를 모르는 데서 나온다.

```
1. 토큰 분리, 리다이렉션 인식
2. 확장:  중괄호 {a,b} → 틸드 ~ → 변수 $x · 명령 치환 $(...) · 산술 $((...))
3. 단어 분리 (IFS)        ← 따옴표 없는 확장 결과만
4. 경로명 확장 (glob *)   ← 따옴표 없는 확장 결과만
5. 따옴표 제거 → 실행
```

→ **변수는 항상 큰따옴표로**: `"$file"`, `"$@"`. 공백·`*`가 들어간 값이 쪼개지거나 확장되는 것을 막는다.

종료 코드: 0 = 성공, 그 외 = 실패. `if`, `&&`, `||`, `while`은 모두 종료 코드로 분기한다.

## 문법 요약

```bash
#!/bin/bash
set -euo pipefail        # 실습·운영 스크립트 권장: 오류 시 중단, 미정의 변수 오류, 파이프 실패 감지

name=${1:-default}       # 위치 인자 + 기본값
echo "인자 수: $#, 전체: $*, 스크립트: $0"
shift                    # $2 → $1

# 조건
if [[ -d $dir && -w $dir ]]; then ...; elif [[ $n -gt 10 ]]; then ...; else ...; fi
[[ $s == abc* ]]         # 패턴 매칭
[[ $s =~ ^[0-9]+$ ]]     # 정규식
(( n > 10 ))             # 산술 비교

# 반복
for f in /etc/*.conf; do echo "$f"; done
for u in $(cut -d: -f1 /etc/passwd); do ...; done      # 단어 분리 주의
while IFS=: read -r user _ uid _; do
  (( uid >= 1000 )) && echo "$user"
done < /etc/passwd
for ((i=1; i<=5; i++)); do ...; done

# case
case $1 in
  start|up) do_start ;;
  stop)     do_stop ;;
  *)        echo "Usage: $0 {start|stop}" >&2; exit 1 ;;
esac

# 함수
log() { echo "[$(date +%T)] $*" >&2; }

# 명령 출력 사용
count=$(grep -c ERROR /var/log/app.log)
mapfile -t lines < <(ls /etc)
```

### 테스트 연산자

| 파일 | 문자열 | 숫자 (`[[ ]]` 안) |
|---|---|---|
| `-e` 존재 | `-z` 비어 있음 | `-eq -ne` |
| `-f` 일반 파일 | `-n` 비어 있지 않음 | `-lt -le` |
| `-d` 디렉터리 | `==`, `!=` | `-gt -ge` |
| `-r -w -x` 권한 | `<`, `>` (사전순) | |
| `-s` 크기 > 0 | | |
| `-L` 심볼릭 링크 | | |

### 리다이렉션

| 형태 | 의미 |
|---|---|
| `> f`, `>> f` | stdout 덮어쓰기/추가 |
| `2> f`, `2>&1` | stderr, stderr를 stdout으로 |
| `&> f` | 둘 다 |
| `< f` | stdin |
| `<<'EOF'` | here-doc (따옴표 → 확장 안 함) |
| `<<< "$s"` | here-string |
| `cmd1 \| cmd2` | 파이프 |
| `>&2` | 이 출력을 stderr로 |

순서 주의: `cmd > f 2>&1`(둘 다 f로)과 `cmd 2>&1 > f`(stderr는 터미널로)는 다르다.

## 텍스트 처리 한 줄

```bash
grep -E '^(root|admin):' /etc/passwd
grep -rl 'pattern' /etc 2>/dev/null
awk -F: '$3 >= 1000 {print $1}' /etc/passwd
sed -n '5,10p' f; sed -i 's/old/new/g' f; sed -i '/^#/d' f
cut -d: -f1,7 /etc/passwd
sort -k2 -n -r | uniq -c | head
find / -user alice -type f 2>/dev/null
find /var/log -name '*.log' -mtime +7 -size +10M -exec ls -lh {} +
xargs -0 < <(find . -print0)
```

## 디버깅

- `bash -n script` 문법만 검사, `bash -x script` 실행 추적, 스크립트 안에서 `set -x` / `set +x`.
- `shellcheck script` (EPEL 또는 별도 설치) — 따옴표 누락 등 흔한 실수를 잡아준다. 이 리포 CI에서도 쓴다.

## 자주 하는 실수

| 실수 | 결과 | 바르게 |
|---|---|---|
| `for f in $(ls)` | 공백 파일명 쪼개짐 | `for f in *` |
| `[ $x = y ]` (x가 비면) | `unary operator expected` | `[[ $x == y ]]` 또는 `[ "$x" = y ]` |
| `cat f \| while read l; do n=$((n+1)); done; echo $n` | 서브셸이라 n이 0 | `while ...; done < f` |
| `cd dir; rm -rf *` | cd 실패 시 현재 위치 삭제 | `cd dir || exit 1` |
| 스크립트에 실행 권한 없음 | `Permission denied` | `chmod +x`, shebang 확인 |

## K8s 노드에서는

- kubeadm 노드 준비, 인증서 만료 점검, etcd 백업 cron 등 운영 자동화의 기본 단위.
- 컨테이너 `command: ["sh", "-c", "..."]` 안의 문자열도 같은 규칙 (busybox `sh`는 bash가 아니므로 `[[ ]]`·배열 없음).
- `kubectl ... -o jsonpath` / `-o json | jq` 결과를 반복문으로 처리하는 패턴이 많다.

## 관련 실습

- [scripting/sizeof](../../labs/scripting/sizeof/README.md)
- 이 리포의 `labs/*/verify.sh` 자체가 예제다.
