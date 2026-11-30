# 로드맵

```
CKA ──► EX200 ──► EX294 ──► EX342 ──► EX442
클러스터   단일 노드   노드 자동화   노드 장애복구   노드 성능튜닝
```

## 순서의 근거

1. **CKA**: 클러스터 레벨 오케스트레이션. 노드 트러블슈팅(kubelet, 컨테이너 런타임, 인증서)에서 리눅스 기초가 필요하다는 것을 체감하는 단계.
2. **EX200 (RHCSA)**: 단일 RHEL 노드 운영 기본기. systemd, 스토리지(LVM, Stratis), SELinux, 방화벽, 사용자·권한.
3. **EX294 (RHCE)**: EX200에서 손으로 하던 작업을 Ansible로 자동화. 이 시점부터 `labs/_infra`를 Ansible로 재구성한다.
4. **EX342**: 부팅 과정, systemd, 스토리지 계층, SELinux, 네트워크 스택이 망가졌을 때 복구할 수 있는 구조적 이해. 이게 선행돼야 EX442의 정밀 튜닝을 흡수하기 쉽다.
5. **EX442**: 서브시스템별 커널 파라미터 튜닝. cgroups, NUMA, I/O, 네트워크 튜닝.

## 쿠버네티스와의 연계

| 시험 | K8s 관점에서 채워주는 역량 |
|---|---|
| CKA | 클러스터 레벨 오케스트레이션 |
| EX200 | 워커 노드 OS 기본 운영 |
| EX294 | 노드 프로비저닝·구성 자동화 |
| EX342 | 워커 노드의 OS·네트워크·스토리지 장애 대응 |
| EX442 | 고성능 컨테이너 워크로드를 위한 노드 커널·cgroups·네트워크 튜닝 |

## 개념 ↔ 시험 매트릭스

| concepts/ | CKA | EX200 | EX294 | EX342 | EX442 |
|---|:-:|:-:|:-:|:-:|:-:|
| boot | | ● | | ● | |
| systemd | ○ | ● | ○ | ● | ○ |
| storage | ● | ● | ○ | ● | ● |
| selinux | | ● | ○ | ● | |
| networking | ● | ● | ○ | ● | ● |
| cgroups-namespaces | ○ | | | ○ | ● |
| kernel-tuning | | ○ | | ○ | ● |
| observability | ○ | ○ | | ● | ● |
| kubernetes | ● | | | | |
| users-permissions | ○ | ● | ○ | ● | |
| packages | ○ | ● | ○ | ● | |
| shell-scripting | ○ | ● | ○ | ○ | |
| automation | | | ● | ○ | |

● 핵심 ○ 관련
