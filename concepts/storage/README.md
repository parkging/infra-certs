# 스토리지 계층 (블록 장치 → 파티션 → LVM → 파일시스템 → 마운트)

## 핵심 모델

```
물리/가상 디스크      /dev/sda, /dev/vdb, /dev/nvme0n1
  └─ 파티션 (GPT)     /dev/vdb1                         ← parted, fdisk, gdisk
      └─ (선택) LUKS  /dev/mapper/luks-<uuid>           ← cryptsetup
          └─ LVM PV   pvcreate
              └─ VG   vgcreate vg_data /dev/vdb1        ← PE(기본 4MiB) 단위로 쪼갬
                  └─ LV  /dev/vg_data/lv_app            ← lvcreate
                      └─ 파일시스템  XFS / ext4 / vfat  ← mkfs.*
                          └─ 마운트  /etc/fstab, systemd .mount, autofs
```

- 각 층은 **위 층에 블록 장치를 제공**한다. `lsblk`가 이 트리를 그대로 보여준다.
- 문제 해결은 아래에서 위로: 장치가 보이나 → 파티션 테이블 → PV/VG/LV 활성 → FS 무결성 → 마운트.
- **XFS는 축소 불가** (확장만). ext4는 언마운트 후 축소 가능.
- Stratis: 풀 기반 볼륨 관리(XFS 위). RHEL 10에도 있으나 현행 EX200 목록에는 없다.

## 주요 명령·파일

| 목적 | 명령 |
|---|---|
| 전체 트리 | `lsblk -f`, `blkid` |
| 파티션 (GPT) | `parted /dev/vdb mklabel gpt`, `parted /dev/vdb mkpart data 1MiB 1GiB` |
| 파티션 인식 갱신 | `partprobe`, `udevadm settle` |
| PV/VG/LV 조회 | `pvs`, `vgs`, `lvs -a -o +devices` |
| 생성 | `pvcreate`, `vgcreate -s 8M vg /dev/vdb1`, `lvcreate -n lv -L 500M vg` / `-l 100%FREE` / `-l 50` (PE 개수) |
| LV 확장 + FS 확장 | `lvextend -r -L +500M /dev/vg/lv` (`-r`이 FS까지 늘림) |
| VG 확장 | `vgextend vg /dev/vdc1` |
| 수동 FS 확장 | XFS: `xfs_growfs /mnt`, ext4: `resize2fs /dev/vg/lv` |
| swap | `mkswap /dev/vg/swap`, `swapon -a`, `swapon --show` |
| 마운트 확인·검증 | `findmnt`, `findmnt --verify` |
| NFS | `mount -t nfs srv:/export /mnt`, `showmount -e srv` |
| LVM 메타데이터 백업 | `/etc/lvm/backup/<vg>`, `/etc/lvm/archive/`, `vgcfgrestore` |

### fstab 한 줄

```
UUID=1b2c...  /data  xfs   defaults            0 0
UUID=9f8e...  none   swap  defaults            0 0
srv:/export   /nfs   nfs   defaults,_netdev    0 0
```

UUID는 `blkid`에서. 라벨로 쓰려면 `xfs_admin -L data /dev/vg/lv` 후 `LABEL=data`.

### autofs (EX200)

```bash
dnf install -y autofs
# /etc/auto.master.d/home.autofs
/rhome  /etc/auto.rhome
# /etc/auto.rhome  (와일드카드: 사용자별 홈)
*  -rw,sync  nfs.example.com:/home/&
systemctl enable --now autofs
```

## 자주 망가지는 지점과 복구 (EX342)

| 증상 | 확인 | 복구 |
|---|---|---|
| 부팅 시 emergency, fstab 마운트 실패 | `journalctl -b -p err`, `systemctl --failed` | fstab 수정, 임시로 `nofail` |
| LV가 안 보임 | `lvs`에 `-a` 속성, `vgs` | `vgchange -ay vg` |
| PV 디스크 교체 후 VG 깨짐 (`Couldn't find device with uuid`) | `pvs` | `pvcreate --uuid <uuid> --restorefile /etc/lvm/archive/...` → `vgcfgrestore vg` |
| 실수로 `lvremove` | `/etc/lvm/archive/` | `vgcfgrestore -l vg`로 시점 확인 → `vgcfgrestore -f <file> vg` (데이터는 덮어쓰지 않았다면 살아 있음) |
| XFS 마운트 실패 `Structure needs cleaning` | `dmesg` | 언마운트 상태에서 `xfs_repair /dev/...` (로그 문제면 최후에 `-L`) |
| ext4 손상 | | `e2fsck -f /dev/...` |
| LUKS 열리지 않음 | `cryptsetup luksDump` | 키 슬롯 확인, 헤더 백업(`luksHeaderBackup`)에서 복원 |
| 디스크 가득 참인데 `du` 합계는 작음 | `lsof +L1` | 삭제됐지만 열린 파일 → 프로세스 재시작 |
| inode 고갈 | `df -i` | 작은 파일 정리 |

### LUKS 기본

```bash
cryptsetup luksFormat /dev/vdc1
cryptsetup open /dev/vdc1 secret        # → /dev/mapper/secret
# /etc/crypttab:  secret  UUID=<luks uuid>  none
cryptsetup luksHeaderBackup /dev/vdc1 --header-backup-file /root/vdc1.hdr
```

## 튜닝 포인트 (EX442)

- I/O 스케줄러: `cat /sys/block/vdb/queue/scheduler` → `none`(NVMe/가상 디스크), `mq-deadline`, `bfq`. 영구 설정은 udev 규칙이나 tuned.
- readahead: `blockdev --getra/--setra`, `/sys/block/*/queue/read_ahead_kb`
- dirty page writeback: `vm.dirty_ratio`, `vm.dirty_background_ratio`, `vm.dirty_expire_centisecs` → [kernel-tuning](../kernel-tuning/README.md)
- XFS 레이아웃: `mkfs.xfs -d su=,sw=` (RAID 스트라이프 맞춤), 외부 로그 `-l logdev=`
- 마운트 옵션: `noatime`
- 측정: `iostat -xz 1`, `fio`

## K8s 노드에서는

- PV의 실체는 결국 노드의 블록 장치/마운트다. `kubectl get pv -o yaml`의 `spec.csi` / `hostPath` / `local` → 노드에서 `findmnt | grep kubelet`.
- kubelet 볼륨 경로: `/var/lib/kubelet/pods/<uid>/volumes/`
- local-path / LVM 기반 CSI(TopoLVM 등)는 이 문서의 LVM을 그대로 쓴다.
- 노드 디스크 압박 → `DiskPressure` 조건, 이미지 GC. `crictl rmi --prune`, `/var/lib/containerd` 용량 확인.
- StorageClass `reclaimPolicy: Delete`면 PVC 삭제 시 실제 볼륨도 삭제된다. 중요 데이터는 `Retain`.

## 관련 실습

- [storage/lvm-extend](../../labs/storage/lvm-extend/README.md)
- [boot/fstab-typo](../../labs/boot/fstab-typo/README.md)
- [storage/autofs-nfs](../../labs/storage/autofs-nfs/README.md)
- [storage/lvm-restore](../../labs/storage/lvm-restore/README.md)
