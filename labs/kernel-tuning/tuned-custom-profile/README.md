# tuned-custom-profile

- 주제: kernel-tuning
- 종류: 구성
- 대상: RHEL 10 계열 VM 1대
- 관련 시험: EX442 (EX200: tuned 프로파일 선택)
- 제한 시간: 15분

```bash
sudo ./setup.sh     # tuned 설치, 실습 흔적 정리
```

## 요구사항

1. `lab-db`라는 tuned 사용자 프로파일을 만든다. `throughput-performance`를 상속한다.
2. 이 프로파일은 다음 값을 설정한다.
   - `vm.swappiness = 10`
   - `vm.dirty_background_ratio = 5`
   - `vm.dirty_ratio = 20`
   - 투명 huge page(THP) `never`
3. `lab-db`를 활성 프로파일로 만들고 `tuned-adm verify`를 통과시킨다.
4. `/etc/sysctl.d/`에 같은 값을 따로 쓰지 않는다 (tuned로만 관리).
