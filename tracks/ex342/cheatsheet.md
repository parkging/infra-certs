# EX342 치트시트

| 영역 | 첫 명령 |
|---|---|
| 무엇이 실패했나 | `systemctl --failed`, `journalctl -xb -p err` |
| 부팅 | GRUB `e` → `rd.break` / `systemd.unit=emergency.target`, `lsinitrd`, `dracut -f`, `grubby --info=ALL` |
| 하드웨어 | `lspci -k`, `lsusb`, `lsblk`, `dmidecode -t memory`, `dmesg -T \| grep -i err` |
| 커널 모듈 | `lsmod`, `modinfo`, `modprobe`, `/etc/modprobe.d/`, 블랙리스트 `modprobe.blacklist=x` |
| 파일시스템 | `xfs_repair -n` (점검만) → `xfs_repair`, `e2fsck -f` |
| LVM | `pvs/vgs/lvs`, `vgcfgrestore -l vg`, `vgchange -ay` |
| LUKS | `cryptsetup luksDump`, `luksHeaderBackup/Restore`, `/etc/crypttab` |
| RPM | `rpm -V pkg`, `rpm -Va`, `rpmdb --rebuilddb`, `dnf check`, `dnf history undo` |
| 네트워크 | `ip -br a`, `ip r`, `ss -tulpn`, `nmcli`, `tcpdump -nn -i any port X` |
| 애플리케이션 | `ldd`, `strace -f -o`, `ltrace`, `valgrind --leak-check=full`, `coredumpctl` |
| SELinux | `ausearch -m AVC -ts recent`, `sealert -a /var/log/audit/audit.log` |
| PAM | `/etc/pam.d/`, `authselect current`, `authselect check`, `faillock --user u` |
| 계정 정책 | `chage -l u`, `/etc/login.defs`, `/etc/security/pwquality.conf` |
| 중앙 로그 | rsyslog `*.* @@host:514` / `imtcp` |
| AIDE | `aide --init`, `aide --check` |
| Web console | `systemctl enable --now cockpit.socket` (:9090) |
| kdump | `kdumpctl estimate`, `kdumpctl status`, `/var/crash/` |
| 정보 수집 | `sos report --batch` |
