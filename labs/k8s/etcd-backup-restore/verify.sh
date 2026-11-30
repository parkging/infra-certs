#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_root
echo "verify: etcd-backup-restore"
check "스냅샷 파일 존재" test -s /opt/lab-backup/etcd-snap.db
check "스냅샷 상태 조회 가능" bash -c 'etcdutl snapshot status /opt/lab-backup/etcd-snap.db 2>/dev/null || ETCDCTL_API=3 etcdctl snapshot status /opt/lab-backup/etcd-snap.db'
check "etcd manifest 가 /var/lib/etcd-restore 사용" grep -q '/var/lib/etcd-restore' /etc/kubernetes/manifests/etcd.yaml
check "apiserver 응답" kc get --raw /readyz
check "lab-etcd/precious 복구됨 (answer=42)" bash -c '[[ $(kubectl --kubeconfig ${KUBECONFIG:-/etc/kubernetes/admin.conf} -n lab-etcd get cm precious -o jsonpath="{.data.answer}") == 42 ]]'
summary
