# account-locked

- 주제: security (PAM, 계정 정책)
- 종류: 트러블슈팅
- 대상: RHEL 10 계열 VM 1대
- 관련 시험: EX342 (인증 문제), EX200 (사용자)
- 제한 시간: 15분

```bash
sudo ./setup.sh
sudo ./break.sh
```

## 시나리오

개발자 `devuser`가 "비밀번호(`Dev-Pass-1`)를 맞게 넣는데 로그인이 안 된다"고 한다.

```bash
su - devuser        # 일반 사용자 셸에서 시도
ssh devuser@localhost
```

## 요구사항

- `devuser`가 비밀번호 `Dev-Pass-1`로 로그인해 bash 셸을 얻을 수 있다.
- 비밀번호를 바꾸지 말고 원인을 고친다.
- 다른 사용자의 로그인 정책을 느슨하게 만들지 않는다 (PAM 파일 전체를 우회하는 식의 수정 금지).
