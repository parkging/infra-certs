# 풀이: memory-limit

## 방법 A: set-property (drop-in 자동 생성)

```bash
# slice 는 존재하지 않아도 set-property 로 속성 파일이 생성된다
systemctl set-property lab-batch.slice CPUQuota=30% MemoryMax=300M
systemctl set-property lab-hog.service MemoryHigh=200M

# Slice= 는 set-property 로 바꿀 수 없다 → drop-in
systemctl edit lab-hog.service
#   [Service]
#   Slice=lab-batch.slice
systemctl restart lab-hog.service
```

## 방법 B: 파일 직접

```ini
# /etc/systemd/system/lab-batch.slice
[Unit]
Description=Lab batch slice

[Slice]
CPUQuota=30%
MemoryMax=300M
```

```ini
# /etc/systemd/system/lab-hog.service.d/override.conf
[Service]
Slice=lab-batch.slice
MemoryHigh=200M
```

```bash
systemctl daemon-reload && systemctl restart lab-hog.service
```

## 확인

```bash
systemd-cgls -u lab-batch.slice
systemd-cgtop                                   # CPU가 30% 근처로
cat /sys/fs/cgroup/lab-batch.slice/cpu.max      # 30000 100000
cat /sys/fs/cgroup/lab-batch.slice/lab-hog.service/memory.high
cat /sys/fs/cgroup/lab-batch.slice/lab-hog.service/memory.events   # high 카운트 증가
cat /sys/fs/cgroup/lab-batch.slice/cpu.stat     # nr_throttled 증가
```

## 배운 점

- `MemoryHigh`는 스로틀/회수, `MemoryMax`는 OOM kill. 이 실습에서 hog는 최대 600MiB를 원하므로 High에서 강하게 눌리고, 슬라이스 Max를 넘으면 kill → `Restart=always`로 재시작된다. `journalctl -k | grep -i oom` 확인.
- `--runtime` 을 붙이면 `/run`에 쓰여 재부팅 시 사라진다.

## K8s 노드에서는

`kubepods.slice` 아래 구조가 똑같다. Pod의 `limits.memory` → `memory.max`, `limits.cpu` → `cpu.max`. 노드에서 `systemd-cgls -u kubepods.slice`로 확인해 보기.
