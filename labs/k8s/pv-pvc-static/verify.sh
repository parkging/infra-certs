#!/usr/bin/env bash
source "$(dirname "$0")/../../_lib/common.sh"
require_kubectl
echo "verify: pv-pvc-static"
jp() { kc "${@:2}" -o jsonpath="$1"; }
export -f jp kc
check "PV 용량 1Gi" bash -c '[[ $(jp "{.spec.capacity.storage}" get pv lab-pv) == 1Gi ]]'
check "PV RWO" bash -c '[[ $(jp "{.spec.accessModes[*]}" get pv lab-pv) == ReadWriteOnce ]]'
check "PV Retain" bash -c '[[ $(jp "{.spec.persistentVolumeReclaimPolicy}" get pv lab-pv) == Retain ]]'
check "PV storageClassName manual" bash -c '[[ $(jp "{.spec.storageClassName}" get pv lab-pv) == manual ]]'
check "PV hostPath /mnt/lab-pv" bash -c '[[ $(jp "{.spec.hostPath.path}" get pv lab-pv) == /mnt/lab-pv ]]'
check "PVC 500Mi 요청" bash -c '[[ $(jp "{.spec.resources.requests.storage}" -n lab-st get pvc lab-pvc) == 500Mi ]]'
check "PVC Bound → lab-pv" bash -c '[[ $(jp "{.status.phase}/{.spec.volumeName}" -n lab-st get pvc lab-pvc) == Bound/lab-pv ]]'
check "writer Running" bash -c '[[ $(jp "{.status.phase}" -n lab-st get pod writer) == Running ]]'
check "writer 가 lab-pvc 를 /data 에 마운트" bash -c '
  [[ $(jp "{.spec.volumes[?(@.persistentVolumeClaim.claimName==\"lab-pvc\")].name}" -n lab-st get pod writer) != "" ]] &&
  kc -n lab-st exec writer -- sh -c "mount | grep -q \" /data \""'
check "/data/hello.txt 내용" bash -c '[[ $(kc -n lab-st exec writer -- cat /data/hello.txt) == hello-pv ]]'
summary
