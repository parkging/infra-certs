# ansible

EX294 연습장이자 실습 환경 구성 도구. `labs/*/setup.sh`가 손으로 하던 일을 role로 옮겨 간다.

```
ansible.cfg               기본 설정 (이 디렉터리에서 실행)
ansible-navigator.yml     navigator 설정 (EE 없이 로컬 ansible 사용)
requirements.yml          필요한 collection
inventories/
  inventory.example.ini   예시. inventory.local.ini 로 복사해서 사용 (git 제외)
  group_vars/
roles/
  common/                 시간 동기화, 기본 패키지, 저널 영구화
  selinux_httpd/          labs/selinux/httpd-custom-docroot 의 "정답 상태"
  k8s_node_prep/          kubeadm 노드 사전 준비 (swap, 모듈, sysctl, containerd, kubelet)
playbooks/
  site.yml                전체
  lab-selinux-httpd.yml
  k8s-nodes.yml
```

## 사용

```bash
cd ansible
cp inventories/inventory.example.ini inventories/inventory.local.ini   # 실제 호스트로 수정
ansible-galaxy collection install -r requirements.yml -p collections
ansible all -m ping
ansible-playbook playbooks/site.yml --check --diff
ansible-playbook playbooks/site.yml
# 또는
ansible-navigator run playbooks/site.yml
```

## EX294 연습 아이디어

- 각 `labs/*/solution.md`의 "정답 상태"를 role로 만들고, 실습의 `verify.sh`로 채점한다.
  예: `lab-selinux-httpd.yml` 실행 → `labs/selinux/httpd-custom-docroot/verify.sh` 가 전부 PASS여야 한다.
- 아직 role이 없는 실습: users/collab-dir, storage/lvm-extend, storage/autofs-nfs, systemd/timer-cron, networking/nmcli-static
  → 직접 작성해 보기 (EX294 범위의 user, lvg/lvol, cron, nmcli, firewalld 모듈 연습).
