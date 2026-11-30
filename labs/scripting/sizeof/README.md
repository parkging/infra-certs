# sizeof

- 주제: scripting
- 종류: 구성
- 대상: RHEL 10 계열 VM 1대
- 관련 시험: EX200 (셸 스크립트)
- 제한 시간: 15분

## 요구사항

실행 가능한 스크립트 `/usr/local/bin/sizeof`를 작성한다.

1. 인자로 받은 각 경로에 대해 한 줄씩 `<경로>: <KiB 단위 크기>` 를 표준 출력에 쓴다 (`du -sk` 기준 숫자).
2. 인자가 없으면 `Usage: sizeof DIR...` 를 **표준 에러**로 출력하고 종료 코드 `1`.
3. 디렉터리가 아닌 인자는 `<경로>: not a directory` 를 표준 에러로 출력하고 다음 인자를 계속 처리한다. 이런 인자가 하나라도 있었다면 마지막에 종료 코드 `2`.
4. 문제없으면 종료 코드 `0`.

```
$ sizeof /etc /nonexist /usr/share/doc
/etc: 24576
/nonexist: not a directory      ← stderr
/usr/share/doc: 18300
$ echo $?
2
```
