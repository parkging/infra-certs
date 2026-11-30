# nmcli-static

- 주제: networking
- 종류: 구성
- 대상: RHEL 10 계열 VM 1대 (원격 접속 중인 NIC는 건드리지 않음 — 가상 dummy 장치 사용)
- 관련 시험: EX200
- 제한 시간: 10분

```bash
sudo ./setup.sh     # NetworkManager, firewalld 실행 확인만
```

## 요구사항

1. 이름 `lab-static`, 장치 `lab0`인 **dummy** 타입 연결을 만든다.
2. IPv4 `10.99.0.10/24`, 게이트웨이 없음, IPv6 `fd00:99::10/64`, 모두 수동(manual).
3. DNS 검색 도메인 `lab.example`을 이 연결에 설정한다.
4. 부팅 시 자동 연결된다.
5. 호스트명 `labhost.lab.example`이 `10.99.0.10`으로 해석된다 (`/etc/hosts`).
6. firewalld 기본 zone에서 `8443/tcp`를 영구 허용하고 런타임에도 반영한다.
