# 풀이: fstab-typo

## 진단

부팅 중 `/data` 마운트 대기(최대 90초) 후 `You are in emergency mode` → root 비밀번호 입력.

```bash
journalctl -xb -p err       # dev-disk-by\x2duuid-....device 시간 초과, data.mount 실패
systemctl --failed
findmnt --verify            # 없는 UUID, 알 수 없는 fs 타입 'xsf' 보고
blkid                       # 실제 UUID 확인
```

## 원인

fstab의 `/data` 줄에 UUID 오타와 파일시스템 타입 오타(`xsf`) 두 개.

## 복구

```bash
mount -o remount,rw /          # emergency 모드에서 루트가 ro일 때
vi /etc/fstab                  # UUID=<blkid 값>  /data  xfs  defaults  0 0
systemctl daemon-reload
findmnt --verify
mount -a
systemctl default              # 또는 reboot
```

## 배운 점

- fstab 수정 후에는 항상 `findmnt --verify` + `mount -a` 를 재부팅 **전**에.
- 필수 아닌 디스크는 `nofail`을 붙이면 부팅을 막지 않는다 (시험 요구사항에 따라).
- systemd는 fstab을 `.mount` unit으로 변환한다. 수정 후 `daemon-reload`.

## K8s 노드에서는

- 노드의 `/var/lib/containerd`나 로컬 PV 디스크가 fstab에서 깨지면 노드가 아예 안 올라온다. 콘솔 접근 경로(IPMI, 하이퍼바이저 콘솔)를 미리 확보해둘 것.
