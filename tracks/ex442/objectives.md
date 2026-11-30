# EX442 (Red Hat Certified Specialist in Performance Tuning) 출제 범위

> 기준: **RHEL 10** (공식 페이지 "based on Red Hat Enterprise Linux 10"). 시험 시간 4시간. 확인일: 2026-11-30
> 원문: https://www.redhat.com/en/services/training/ex442-red-hat-certificate-expertise-performance-tuning-exam
> 커뮤니티에 2026년 과정·시험 개편 언급이 있음(비공식). 응시 전 재확인.

## 시스템 동작 분석 유틸리티 → [observability](../../concepts/observability/README.md)
- [ ] vmstat, iostat, mpstat, sar, top 등
- [ ] Performance Co-Pilot (PCP)
- [ ] dmesg, dmidecode, sos report

## 커널 동작 모니터링·변경 → [kernel-tuning](../../concepts/kernel-tuning/README.md)
- [ ] /proc/sys, sysctl, /sys로 런타임 파라미터 조정
- [ ] 커널 모듈 파라미터 설정

## 시스템·애플리케이션 성능 분석
- [ ] ps, top, Valgrind 등으로 애플리케이션 분석
- [ ] SystemTap 스크립트 사용
- [ ] eBPF 도구 사용 (bcc-tools, bpftrace)
- [ ] 성능 기준으로 애플리케이션 버전 선택

## 실행 중인 시스템 튜닝 → [cgroups-namespaces](../../concepts/cgroups-namespaces/README.md)
- [ ] 프로세스 우선순위 조정
- [ ] tuned 프로파일 선택·작성
  - 실습: [labs/kernel-tuning/tuned-custom-profile](../../labs/kernel-tuning/tuned-custom-profile/README.md)
- [ ] control groups(cgroups v2) 사용
- [ ] systemd 리소스 제약 (slice, CPUQuota, MemoryMax 등)
  - 실습: [labs/cgroups-namespaces/memory-limit](../../labs/cgroups-namespaces/memory-limit/README.md)

## 메모리 사용 튜닝
- [ ] 대체 페이지 크기 (hugepages, THP)
- [ ] 메모리 overcommit
- [ ] swap 동작 (swappiness 등)
- [ ] NUMA 배치 (numactl, numad)
- [ ] SYSV 공유 메모리 한도
  - 실습: [labs/kernel-tuning/sysctl-memory-net](../../labs/kernel-tuning/sysctl-memory-net/README.md)

## 디스크·파일 서브시스템 → [storage](../../concepts/storage/README.md)
- [ ] I/O 스케줄러 선택
- [ ] 파일시스템 레이아웃 (stripe, log 위치 등)
- [ ] dirty page writeback 튜닝

## 네트워크 성능 → [networking](../../concepts/networking/README.md)
- [ ] 대역폭·RTT로 버퍼 크기 산정 (BDP)
- [ ] 시스템 네트워크 버퍼 튜닝
- [ ] UDP 버퍼 튜닝
  - 실습: [labs/kernel-tuning/sysctl-memory-net](../../labs/kernel-tuning/sysctl-memory-net/README.md)

## K8s 노드에서는
- kubelet CPU Manager(static), Topology Manager, hugepages 리소스, QoS 클래스와 cgroup 매핑
