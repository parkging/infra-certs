# lvm-extend

- 주제: storage
- 종류: 구성
- 대상: RHEL 10 계열 VM 1대 + 빈 디스크 1개 (2 GiB 이상, `LAB_DISK`, 기본 `/dev/vdb`)
- 관련 시험: EX200
- 제한 시간: 15분

## 시나리오

`setup.sh`가 `vg_lab` VG와 300 MiB짜리 `lv_app`(XFS, `/lab/app`)를 만들어 둔다. 애플리케이션 데이터가 늘었다.

```bash
sudo LAB_DISK=/dev/vdb ./setup.sh
```

## 요구사항

1. `lv_app`을 **언마운트하지 않고** 800 MiB(±5%)로 늘리고 파일시스템도 함께 확장한다. 기존 데이터(`/lab/app/data.bin`)는 그대로여야 한다.
2. `vg_lab`에 256 MiB짜리 `lv_swap`을 만들어 swap으로 쓰고, 재부팅 후에도 활성화되게 한다.
3. `vg_lab`에 PE 개수 기준으로 `lv_logs` 를 **25 extents** 크기로 만들고 ext4로 포맷해 `/lab/logs`에 **UUID로** 영구 마운트한다.
4. `/etc/fstab`은 `findmnt --verify`를 통과해야 한다.
