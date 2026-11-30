# 패키지 관리 (RPM, DNF, 리포지토리, Flatpak)

## 핵심 모델

```
dnf (의존성 해결, 리포지토리, 트랜잭션 이력)
 ├─ 리포지토리 정의  /etc/yum.repos.d/*.repo   (또는 subscription-manager 가 관리하는 redhat.repo)
 │    └─ 메타데이터 (repodata/)  →  /var/cache/dnf
 └─ rpm (개별 패키지 설치·검증)
      └─ RPM DB  /var/lib/rpm/  (RHEL 10: sqlite)
```

- RHEL 리포지토리: **BaseOS**(OS 핵심, 전통적 수명주기)와 **AppStream**(애플리케이션, 런타임). 둘 다 있어야 일반적인 설치가 된다.
- 설치 미디어(ISO)에도 `BaseOS/`, `AppStream/` 디렉터리가 있다 → 오프라인 로컬 리포로 사용 가능.
- **Flatpak**: 데스크톱 애플리케이션을 런타임과 함께 샌드박스로 배포. 시스템 RPM과 독립. 원격 저장소(remote)에서 받는다.

## 주요 명령·파일

### 리포지토리

```ini
# /etc/yum.repos.d/local.repo
[local-baseos]
name=Local BaseOS
baseurl=file:///mnt/iso/BaseOS
enabled=1
gpgcheck=1
gpgkey=file:///etc/pki/rpm-gpg/RPM-GPG-KEY-redhat-release

[local-appstream]
name=Local AppStream
baseurl=http://repo.example.lab/rhel10/AppStream
enabled=1
gpgcheck=0
```

```bash
dnf config-manager --add-repo http://repo.example.lab/rhel10/BaseOS   # 파일 자동 생성
dnf repolist -v
dnf clean all && dnf makecache
```

ISO 영구 마운트: `/etc/fstab`에 `/root/rhel10.iso  /mnt/iso  iso9660  loop,ro  0 0`.

### DNF

| 목적 | 명령 |
|---|---|
| 검색·정보 | `dnf search x`, `dnf info x`, `dnf list installed 'x*'` |
| 파일로 패키지 찾기 | `dnf provides '*/semanage'`, `dnf provides /usr/bin/dig` |
| 설치·제거·업데이트 | `dnf install/remove/upgrade x`, `dnf upgrade` |
| 그룹 | `dnf group list`, `dnf group install "Development Tools"` |
| 특정 리포만 | `dnf --disablerepo='*' --enablerepo=local-baseos install x` |
| 다운로드만 | `dnf download x` |
| 이력·되돌리기 | `dnf history`, `dnf history info N`, `dnf history undo N` |
| 재설치 (파일 복구) | `dnf reinstall x` |
| 의존성 점검 | `dnf check`, `dnf repoquery --requires x`, `dnf repoquery --whatrequires x` |

### RPM

| 목적 | 명령 |
|---|---|
| 설치 여부·버전 | `rpm -q x`, `rpm -qa \| grep x` |
| 파일 → 패키지 | `rpm -qf /path` |
| 패키지 파일 목록·설정·문서 | `rpm -ql x`, `rpm -qc x`, `rpm -qd x` |
| 설치 전 파일 내용 | `rpm -qlp x.rpm`, `rpm2cpio x.rpm \| cpio -idmv` |
| 스크립트 | `rpm -q --scripts x` |
| 무결성 검증 | `rpm -V x`, `rpm -Va` |
| 서명 | `rpm -K x.rpm`, `rpm --import KEY` |
| DB 재구성 | `rpmdb --rebuilddb` |

### Flatpak (EX200)

```bash
dnf install -y flatpak
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak remotes
flatpak search <키워드>
flatpak install flathub <app-id>          # 시스템 전체 (--user 로 사용자별)
flatpak list
flatpak run <app-id>
flatpak uninstall <app-id>
```

RHEL은 Red Hat이 제공하는 Flatpak 레지스트리(`rhel`)를 기본 remote로 둘 수 있다. 시험에서는 주어진 URL을 쓴다.

## 자주 망가지는 지점과 복구 (EX342)

| 증상 | 확인 | 복구 |
|---|---|---|
| `Error: Failed to download metadata for repo` | `dnf repolist -v`, `curl -I <baseurl>/repodata/repomd.xml` | baseurl 오타, 네트워크, 프록시, ISO 마운트 |
| `GPG check FAILED` | `rpm -qa gpg-pubkey*` | 올바른 키 import, (실습에서만) `gpgcheck=0` |
| `nothing provides libX needed by Y` | `dnf provides`, `dnf repolist` | AppStream 비활성, 버전 고정 문제 |
| `conflicting requests` / `package ... is filtered out by modular filtering` | | 다른 리포의 같은 패키지 충돌 → 리포 정리 |
| RPM DB 손상 (`rpmdb open failed`, `DB_RUNRECOVERY`) | | `/var/lib/rpm` 백업 → `rpmdb --rebuilddb` |
| 라이브러리·바이너리가 없어짐/바뀜 | `rpm -V x`, `rpm -Va` | `dnf reinstall x` |
| 업데이트 후 문제 | `dnf history` | `dnf history undo N` 또는 이전 커널로 부팅 |

## K8s 노드에서는

- kubeadm, kubelet, kubectl은 Kubernetes 공식 리포(`pkgs.k8s.io`)에서 설치한다. 마이너 버전마다 리포 URL이 다르다 → 업그레이드할 때 `.repo`의 버전부터 바꾼다.
- 의도치 않은 업그레이드를 막기 위해 `exclude=kubelet kubeadm kubectl` 을 리포 파일에 두고, 설치할 때만 `--disableexcludes=kubernetes`.
- containerd는 Docker CE 리포의 `containerd.io` 또는 배포판 패키지. 버전과 cgroup 설정을 노드 간에 맞춘다.

## 관련 실습

- [observability/missing-library](../../labs/observability/missing-library/README.md)
