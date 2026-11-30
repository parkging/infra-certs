# 풀이: missing-library

```bash
echo '{"a":1}' | jq .a
# jq: error while loading shared libraries: libXXX.so.N: cannot open shared object file

ldd "$(command -v jq)" | grep 'not found'      # 어떤 라이브러리인지
dnf provides '*/libXXX.so.N'                    # 어느 패키지 소속인지 (또는 rpm -q --whatprovides)
rpm -V <패키지>                                  # missing   /usr/lib64/libXXX.so.N...
dnf reinstall -y <패키지>
rpm -V <패키지> && echo OK
```

`rpm -Va`로 시스템 전체를 볼 수도 있지만 오래 걸리고 설정 파일 변경(`c`)이 섞여 나온다. 의심 패키지부터 좁히는 게 빠르다.

## rpm -V 출력 읽기

```
S.5....T.  c /etc/foo.conf
missing     /usr/lib64/libbar.so.1
```

| 자리 | 의미 |
|---|---|
| S | 크기 |
| M | 모드(권한·타입) |
| 5 | 내용 해시 |
| D | 장치 번호 |
| L | 심볼릭 링크 대상 |
| U / G | 소유자 / 그룹 |
| T | 수정 시각 |
| P | capabilities |
| c (파일 앞) | 설정 파일 |

## 추가 연습

- `strace -f -e trace=openat jq . <<< '{}'` 로 동적 링커가 어느 경로를 뒤지는지 보기.
- `/etc/ld.so.conf.d/` 와 `ldconfig -p`.
