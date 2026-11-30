# fstab-typo

- 주제: boot, storage
- 종류: 트러블슈팅 (재부팅 필요 → VM 콘솔 접속 가능한 상태에서)
- 대상: RHEL 10 계열 VM 1대 + 빈 디스크 1개 (`LAB_DISK`, 기본 `/dev/vdb`)
- 관련 시험: EX200, EX342
- 제한 시간: 15분

> 실행 전 VM 스냅샷 권장.

## 시나리오

동료가 데이터 디스크를 `/data`에 붙이고 fstab에 등록한 뒤 재부팅했다. 서버가 정상적으로 올라오지 않는다.

## 진행

```bash
sudo LAB_DISK=/dev/vdb ./setup.sh
sudo ./break.sh      # 자동으로 재부팅하지는 않는다
sudo reboot          # → 콘솔에서 증상 확인 후 복구
sudo ./verify.sh
```

## 요구사항

- 시스템이 정상 타깃(`multi-user.target` 또는 기본 타깃)으로 부팅된다.
- `/data`는 **UUID로** 마운트되고 `lab-ok` 파일이 보여야 한다.
- 재부팅 후에도 유지.

## 힌트

<details><summary>힌트 1</summary>

emergency 모드에서는 루트가 읽기 전용일 수 있다.

</details>
<details><summary>힌트 2</summary>

`findmnt --verify`, `blkid`

</details>
