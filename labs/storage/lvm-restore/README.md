# lvm-restore

- 주제: storage
- 종류: 트러블슈팅
- 대상: RHEL 10 계열 VM 1대 + 빈 디스크 1개 (`LAB_DISK`, 기본 `/dev/vdb`. **데이터 삭제됨**)
- 관련 시험: EX342
- 제한 시간: 15분

```bash
sudo LAB_DISK=/dev/vdb ./setup.sh   # vg_rescue/lv_db (XFS, /lab/db) 생성, 데이터 기록
sudo ./break.sh                     # 사고 재현
```

## 시나리오

야간 작업자가 "안 쓰는 볼륨 정리"를 하다가 DB 볼륨을 지웠다. 그 뒤로 디스크에는 아무것도 쓰지 않았다.

## 요구사항

- `vg_rescue/lv_db`를 **원래 데이터 그대로** 되살려 `/lab/db`에 마운트한다.
- 파일시스템을 새로 만들면(mkfs) 실패다.
- 복구 전 상태를 망가뜨리지 않도록, 무엇을 되돌리는지 먼저 확인하고 실행한다.

> 참고: 이 복구가 가능한 건 RHEL 기본값이 `issue_discards = 0`이라 LV를 지워도 블록이 실제로 지워지지 않기 때문이다. SSD·thin 풀에서 discard가 켜져 있으면 데이터는 돌아오지 않는다.
