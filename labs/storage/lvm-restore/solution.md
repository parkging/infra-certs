# 풀이: lvm-restore

```bash
lvs vg_rescue                         # lv_db 없음
vgcfgrestore --list vg_rescue         # /etc/lvm/archive/ 의 시점 목록
#   File: /etc/lvm/archive/vg_rescue_00003-xxxx.vg
#   Description: Created *before* executing 'lvremove -qy vg_rescue/lv_db'
#                                                         ↑ 이 파일로 복원

vgcfgrestore -f /etc/lvm/archive/vg_rescue_0000N-xxxx.vg vg_rescue
lvs vg_rescue                         # lv_db, lv_scratch 돌아옴 (비활성)
lvchange -ay vg_rescue/lv_db
xfs_repair -n /dev/vg_rescue/lv_db    # 점검만 (선택)
mount /dev/vg_rescue/lv_db /lab/db
ls /lab/db
```

## 포인트

- `/etc/lvm/archive/`: 메타데이터를 바꾸는 명령 **직전** 상태. `/etc/lvm/backup/`: 마지막 **현재** 상태.
- Description 줄을 보고 "lv_db를 지우기 전" 시점을 골라야 한다. 그보다 이전 시점을 고르면 다른 변경도 되돌아간다.
- 복원한 뒤 다시 지운 적이 없으면 블록 내용이 그대로라 데이터가 살아 있다.
- thin pool 위의 LV라면 `vgcfgrestore --force`가 필요하고 위험하다.
