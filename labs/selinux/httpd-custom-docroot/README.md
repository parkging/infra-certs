# httpd-custom-docroot

- 주제: selinux
- 종류: 트러블슈팅
- 대상: RHEL 10 계열 VM 1대 (SELinux enforcing)
- 관련 시험: EX200, EX342
- 제한 시간: 15분

## 시나리오

웹 팀이 문서 루트를 `/srv/web`으로 옮기고 포트를 `8088`로 바꿨다.
그 뒤로 사이트가 열리지 않는다.

## 증상

```bash
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8088/
```

`200`이 나오고 본문에 `hello from /srv/web`이 보여야 하는데 그렇지 않다.

## 제약

- SELinux는 **enforcing을 유지**한다. `setenforce 0`, permissive 전환은 오답.
- 복구 결과가 **재부팅/relabel 후에도 유지**되어야 한다 (`chcon`만으로는 부족).
- httpd는 부팅 시 자동 시작되어야 한다.

## 힌트

<details><summary>힌트 1</summary>

거부 로그는 어디에 남을까? `ausearch -m AVC -ts recent`

</details>
<details><summary>힌트 2</summary>

막힌 것이 하나가 아닐 수 있다. 파일 쪽과 포트 쪽을 각각 보자.

</details>
