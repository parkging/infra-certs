# EX442 모의 01 (직접 작성, 4시간 목표, RHEL 10)

1. PCP를 설치해 1분 간격으로 로깅하고, 지난 10분 동안 디스크 I/O가 가장 많았던 장치를 아카이브에서 찾아라.
2. [tuned-custom-profile](../../../labs/kernel-tuning/tuned-custom-profile/README.md)
3. [memory-limit](../../../labs/cgroups-namespaces/memory-limit/README.md)
4. 2MiB hugepages 256개를 영구 예약하고 `/proc/meminfo`로 확인.
5. 애플리케이션이 공유 메모리 세그먼트 4GiB, 세그먼트 수 8192를 요구한다. SysV 한도를 맞춰라.
6. RTT 80ms, 10 Gbit/s 링크에 맞게 TCP 수신/송신 버퍼 최댓값을 산정·설정하라.
7. UDP 수신 드롭이 발생한다. 드롭을 확인하는 카운터를 찾고 버퍼를 늘려라.
8. `/dev/vdb`의 I/O 스케줄러를 `mq-deadline`으로 영구 설정 (udev 규칙 또는 tuned).
9. `vm.dirty_background_bytes`를 64MiB, `vm.dirty_bytes`를 256MiB로.
10. eBPF 도구로 지난 30초간 블록 I/O 지연 분포를 출력하라.
11. 메모리 누수가 있는 프로그램(직접 작성한 C 코드)을 valgrind로 분석해 누수 줄을 찾아라.
12. 같은 기능의 두 버전 애플리케이션 중 `perf stat` 기준으로 더 빠른 것을 골라 기본 경로에 설치하라.
