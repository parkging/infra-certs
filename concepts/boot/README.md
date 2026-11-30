# 부팅 과정 (펌웨어 → GRUB2 → 커널 → initramfs → systemd)

## 핵심 모델

```
UEFI 펌웨어
  └─ /boot/efi/EFI/redhat/shimx64.efi   (Secure Boot 서명 검증)
       └─ grubx64.efi                   (GRUB2)
            ├─ /boot/grub2/grub.cfg 또는 /boot/efi/EFI/redhat/grub.cfg
            └─ /boot/loader/entries/*.conf   (BLS: 커널별 부트 엔트리)
                 ├─ vmlinuz-<ver>            커널
                 └─ initramfs-<ver>.img      임시 루트 (dracut이 생성)
                      └─ initramfs 안의 systemd
                           ├─ 드라이버 로드, LVM/LUKS/RAID 활성화
                           ├─ root= 파일시스템을 /sysroot 에 마운트
                           └─ switch-root → 실제 루트의 /usr/lib/systemd/systemd (PID 1)
                                └─ default.target (보통 multi-user 또는 graphical)
```

- **BLS (Boot Loader Specification)**: RHEL 8부터 커널마다 `/boot/loader/entries/<machine-id>-<ver>.conf` 파일 하나. 커널 인자는 여기와 `/etc/kernel/cmdline`에 있다. `grub.cfg`를 직접 고치지 않는다.
- **initramfs**: 실제 루트를 마운트하기 위한 최소 환경. 루트가 LVM, LUKS, iSCSI, multipath 위에 있으면 그 도구가 initramfs에 들어 있어야 한다.
- **systemd 타깃**: 부팅의 도착지. `rescue.target`(단일 사용자, 로컬 FS 마운트), `emergency.target`(루트만 읽기 전용, 거의 아무것도 안 함).

## 주요 명령·파일

| 목적 | 명령/파일 |
|---|---|
| 부트 엔트리 목록 | `grubby --info=ALL` |
| 기본 커널 확인/변경 | `grubby --default-kernel`, `grubby --set-default=/boot/vmlinuz-<ver>` |
| 커널 인자 추가/삭제 (전체) | `grubby --update-kernel=ALL --args="quiet"` / `--remove-args="rhgb"` |
| GRUB 기본 설정 | `/etc/default/grub` → 반영: `grub2-mkconfig -o /boot/grub2/grub.cfg` |
| 현재 부팅 인자 | `cat /proc/cmdline` |
| initramfs 재생성 | `dracut -f` (현재 커널), `dracut -f --kver <ver>` |
| initramfs 내용 확인 | `lsinitrd`, `lsinitrd -m` (포함 모듈) |
| 기본 타깃 | `systemctl get-default`, `systemctl set-default multi-user.target` |
| 지금 타깃 전환 | `systemctl isolate rescue.target` |
| 부팅 시간 분석 | `systemd-analyze`, `systemd-analyze blame`, `systemd-analyze critical-chain` |
| 이전 부팅 로그 | `journalctl -b -1` (영구 저널 필요) |

### GRUB 메뉴에서 한 번만 바꾸기

부트 메뉴에서 `e` → `linux` 줄 끝에 인자 추가 → `Ctrl+x`.

| 추가할 인자 | 효과 |
|---|---|
| `systemd.unit=rescue.target` | rescue 모드 (root 비밀번호 필요) |
| `systemd.unit=emergency.target` | emergency 모드 (root 비밀번호 필요) |
| `rd.break` | initramfs 단계에서 멈춤. 실제 루트는 `/sysroot`에 읽기 전용 |
| `init=/bin/bash` | PID 1을 bash로. 최후의 수단 |
| `rd.debug`, `systemd.log_level=debug` | 부팅 디버그 출력 |

## 자주 망가지는 지점과 복구

### root 비밀번호 분실 (EX200 필수)

```bash
# GRUB에서 e → linux 줄 끝에 rd.break → Ctrl+x
mount -o remount,rw /sysroot
chroot /sysroot
passwd root
touch /.autorelabel        # SELinux 라벨 재설정 예약. 빠뜨리면 로그인 불가
exit; exit
```

> rd.break가 막힌 환경이면 `init=/bin/bash` 방식이나 설치 미디어 rescue 모드를 쓴다. RHEL 10.2 실습 VM에서 어떤 방식이 되는지 직접 확인해 둘 것.

### 증상 → 원인 표

| 증상 | 의심 | 확인·복구 |
|---|---|---|
| `Give root password for maintenance` | `/etc/fstab` 오타, 없는 UUID | emergency에서 `mount -o remount,rw /` → fstab 수정 → `systemctl daemon-reload` |
| `dracut-initqueue timeout`, `/dev/mapper/rhel-root does not exist` | initramfs에 드라이버/LVM 누락, `root=` 오타 | `rd.break`나 설치 미디어 rescue → chroot → `dracut -f --kver` |
| `grub>` 프롬프트만 뜸 | grub.cfg 손상/분실 | 수동: `linux`/`initrd`/`boot` 입력 → 부팅 후 `grub2-mkconfig` |
| `grub rescue>` | GRUB 자체 모듈·파일 못 찾음 | 설치 미디어 rescue → 부트로더 재설치 (`dnf reinstall grub2-efi-x64 shim-x64`) |
| 특정 서비스에서 부팅 멈춤 | 서비스 무한 대기 | `systemd.unit=rescue.target` 또는 GRUB에서 `systemd.mask=<svc>` |
| 새 커널에서만 부팅 실패 | 커널/모듈 문제 | GRUB 메뉴에서 이전 커널 선택 → `grubby --set-default` |

### fstab 사고 예방

- 새 줄은 추가 전에 `mount -a` 대신 `findmnt --verify`로 검증.
- 없어도 되는 디스크는 `nofail`, 네트워크 FS는 `_netdev`.

## 튜닝 포인트

- 부팅 시간: `systemd-analyze critical-chain`으로 병목 서비스 찾기.
- 커널 인자 기반 튜닝: `isolcpus=`, `nohz_full=`, `hugepagesz=1G hugepages=N`, `transparent_hugepage=never`, `mitigations=` → [kernel-tuning](../kernel-tuning/README.md)
- `tuned` 프로파일 중 일부(예: `cpu-partitioning`)는 커널 인자까지 바꾼다.

## K8s 노드에서는

- 노드 재부팅 후 NotReady → 먼저 `systemctl status kubelet containerd`, 그리고 swap이 다시 켜지지 않았는지(fstab에 swap 줄), 커널 모듈(`overlay`, `br_netfilter`) 로드 설정(`/etc/modules-load.d/`)이 있는지.
- 커널 업그레이드 후 CNI/CSI 커널 모듈 호환성 문제 → 이전 커널로 부팅해 비교.
- RHEL 10은 cgroup v2 전용으로 본다. kubelet·containerd의 cgroup driver는 `systemd`로 맞춘다 → [cgroups-namespaces](../cgroups-namespaces/README.md)

## 관련 실습

- [boot/fstab-typo](../../labs/boot/fstab-typo/README.md)
- [boot/root-password-recovery](../../labs/boot/root-password-recovery/README.md)
