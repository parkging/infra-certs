# 풀이: sizeof

```bash
#!/bin/bash
if [[ $# -eq 0 ]]; then
    echo "Usage: sizeof DIR..." >&2
    exit 1
fi

rc=0
for d in "$@"; do
    if [[ -d $d ]]; then
        echo "$d: $(du -sk -- "$d" | cut -f1)"
    else
        echo "$d: not a directory" >&2
        rc=2
    fi
done
exit $rc
```

```bash
chmod 755 /usr/local/bin/sizeof
```

## 포인트

- `"$@"`(따옴표 포함)로 공백 있는 인자를 보존. `$*`나 따옴표 없는 `$@`는 단어가 쪼개진다.
- `>&2`로 표준 에러.
- `--`로 `-`로 시작하는 경로를 옵션으로 오해하지 않게.
- `$#` 인자 개수, `$?` 직전 종료 코드, `$0` 스크립트 이름, `shift`.
