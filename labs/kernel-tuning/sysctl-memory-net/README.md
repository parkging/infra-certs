# sysctl-memory-net

- 주제: kernel-tuning
- 종류: 구성
- 대상: RHEL 10 계열 VM 1대 (메모리 2 GiB 이상)
- 관련 시험: EX442
- 제한 시간: 20분

```bash
sudo ./setup.sh
```

## 시나리오

새 DB 서버와 대용량 파일 전송 서버의 요구사항이 왔다. 모든 값은 재부팅 후에도 유지되어야 하며 `/etc/sysctl.d/90-lab.conf` **한 파일**에 둔다.

## 요구사항

1. **hugepages**: 2 MiB 페이지 128개를 예약한다.
2. **SysV 공유 메모리**: 세그먼트 하나 최대 4 GiB, 세그먼트 개수 최대 8192, 시스템 전체 공유 메모리 최대 8 GiB(페이지 4 KiB 기준으로 환산).
3. **TCP 버퍼**: 10 Gbit/s, RTT 40 ms 링크를 기준으로 BDP를 계산한다. 소켓 버퍼 최댓값(`net.core.rmem_max`, `net.core.wmem_max`)과 TCP 자동 조정 최댓값(`net.ipv4.tcp_rmem`, `net.ipv4.tcp_wmem`의 세 번째 값)을 **BDP 이상, BDP의 2배 이하**로 설정한다. 앞의 두 값(min, default)은 현재 값을 유지한다.
4. **overcommit**: 엄격 모드로, 커밋 한도는 swap + 물리 메모리의 80%.
