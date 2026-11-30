# 풀이: lvm-extend

```bash
# 1) 온라인 확장 (-r: 파일시스템까지)
lvextend -r -L 800M /dev/vg_lab/lv_app
df -h /lab/app

# 2) swap
lvcreate -n lv_swap -L 256M vg_lab
mkswap /dev/vg_lab/lv_swap
echo "UUID=$(blkid -s UUID -o value /dev/vg_lab/lv_swap)  none  swap  defaults  0 0" >> /etc/fstab
swapon -a && swapon --show

# 3) extents 기준 (PE 8MiB × 25 = 200MiB)
vgdisplay vg_lab | grep 'PE Size'
lvcreate -n lv_logs -l 25 vg_lab
mkfs.ext4 -q /dev/vg_lab/lv_logs
echo "UUID=$(blkid -s UUID -o value /dev/vg_lab/lv_logs)  /lab/logs  ext4  defaults  0 0" >> /etc/fstab
systemctl daemon-reload
mount -a

# 4)
findmnt --verify
```

## 함정

- `lvextend`만 하고 `-r`/`xfs_growfs`를 빠뜨리면 `df`는 그대로다.
- `-L 800M`(절대값)과 `-L +800M`(증분)을 혼동하지 말 것.
- `-l`은 extents 개수, `-L`은 크기. 시험에서 "extents"라는 말이 나오면 `-l`.
- `swapon -a`로 fstab 줄을 검증해 둘 것.
