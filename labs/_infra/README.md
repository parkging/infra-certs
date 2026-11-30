# 실습 인프라

이 리포는 특정 하이퍼바이저·호스트에 의존하지 않는다. 아래 사양의 VM만 준비되면 된다.
환경별 세부 정보(호스트, IP, 자격 증명)는 `*.local*` 파일에 두며 git에 올라가지 않는다 (`.gitignore`).

## 필요 환경

| 용도 | 구성 | 최소 사양 |
|---|---|---|
| RHEL 실습 (EX200/294/342/442) | RHEL 10.2 VM (시험 기준과 맞춤). EX294는 control 1 + managed 2~3 | 2 vCPU / 2 GiB / 20 GiB + 추가 디스크 2개(스토리지 실습) |
| CKA | kubeadm 클러스터: control-plane 1 + worker 2 (HA 실습 시 CP 3) | CP 2 vCPU / 4 GiB, worker 2 vCPU / 2 GiB |

- RHEL: Red Hat Developer Subscription(무료) 권장. Rocky/Alma 10으로 대체 가능하나 시험은 RHEL 기준. 마이너 버전은 EX342 기준인 10.2에 맞춘다.
- CKA는 시험 환경과 같은 **kubeadm** 기반으로. k3s 등 경량 배포판과는 구성요소 위치가 다르다.
- EX442용 VM은 NUMA·hugepages 실습을 위해 vCPU/메모리를 넉넉히, 가능하면 vNUMA 노드 2개.

## 스냅샷 권장

트러블슈팅 실습(특히 부팅·스토리지)은 VM을 망가뜨린다. `setup.sh` 직후 스냅샷 → 실습 → 롤백 흐름을 쓴다.

## 인벤토리 예시

`inventory.example.ini`를 `inventory.local.ini`로 복사해서 쓴다. EX294 이후에는 `ansible/inventories/`로 옮긴다.
