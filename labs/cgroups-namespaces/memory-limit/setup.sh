#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root; require_rhel_like
require_cmd python3

cat > /usr/local/bin/lab-hog <<'PY'
#!/usr/bin/python3
# 메모리를 조금씩 잡고(최대 ~600MiB, 이후 반복), CPU를 계속 씀
import time
buf = []
while True:
    if len(buf) < 600:
        buf.append(bytearray(1024 * 1024))
    else:
        buf = buf[300:]
    t = time.time()
    while time.time() - t < 0.05:
        pass
PY
chmod 755 /usr/local/bin/lab-hog
restorecon -F /usr/local/bin/lab-hog

rm -rf /etc/systemd/system/lab-hog.service.d /etc/systemd/system/lab-batch.slice* \
       /etc/systemd/system.control/lab-hog.service.d /etc/systemd/system.control/lab-batch.slice.d
cat > /etc/systemd/system/lab-hog.service <<'UNIT'
[Unit]
Description=Lab batch hog

[Service]
ExecStart=/usr/local/bin/lab-hog
Restart=always

[Install]
WantedBy=multi-user.target
UNIT
sha256sum /etc/systemd/system/lab-hog.service | cut -d' ' -f1 > /root/.lab-hog-sum
systemctl daemon-reload
systemctl enable -q --now lab-hog.service
systemctl restart lab-hog.service
info "setup 완료. systemd-cgtop 으로 관찰하세요."
