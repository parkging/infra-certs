# 자동화 (Ansible)

## 핵심 모델

```
컨트롤 노드                                  매니지드 노드 (agent 없음)
 ansible.cfg  ─ 설정                          SSH + Python
 inventory    ─ 대상 호스트·그룹·변수   ──►     모듈이 임시로 복사돼 실행 → JSON 결과 반환
 playbook.yml ─ play = (hosts + tasks)
   └─ task = 모듈 호출 (멱등: 원하는 "상태"를 선언)
 roles/       ─ tasks/handlers/templates/files/vars/defaults 묶음
 collections/ ─ 모듈·role·플러그인 배포 단위 (ansible.posix, community.general, redhat.rhel_system_roles ...)
```

- **멱등성**: 두 번 실행해도 결과가 같아야 한다. `command`/`shell` 모듈은 멱등하지 않으므로 `creates:`, `changed_when:` 으로 보정하거나 전용 모듈을 쓴다.
- **ansible-navigator**: 실행 환경(Execution Environment, 컨테이너 이미지) 안에서 플레이북을 실행하는 도구. 시험에서 `ansible-playbook`과 함께 다룬다.

### 변수 우선순위 (자주 쓰는 것만, 아래로 갈수록 강함)

```
role defaults/  <  inventory group_vars/all  <  group_vars/<group>  <  host_vars/<host>
  <  play vars / vars_files  <  role vars/  <  set_fact / register  <  -e (extra vars)
```

## 주요 명령·파일

| 목적 | 명령 |
|---|---|
| 설정 확인 | `ansible --version` (사용 중인 cfg 경로), `ansible-config dump --only-changed` |
| 인벤토리 확인 | `ansible-inventory --graph`, `ansible-inventory --host x` |
| 연결 테스트 | `ansible all -m ping` |
| ad-hoc | `ansible web -m ansible.builtin.service -a "name=httpd state=started"` |
| 문서 | `ansible-doc -l`, `ansible-doc -s ansible.builtin.lineinfile`, `ansible-navigator doc <mod>` |
| 실행 | `ansible-playbook site.yml [-C --diff] [--limit x] [--tags t]`, `ansible-navigator run site.yml -m stdout` |
| 문법 | `--syntax-check` |
| 단계 실행 | `--step`, `--start-at-task "이름"` |
| vault | `ansible-vault create/edit/view/encrypt/decrypt/rekey f`, 실행 시 `--ask-vault-pass` / `--vault-password-file` |
| role | `ansible-galaxy role init roles/x`, `ansible-galaxy role install -r requirements.yml -p roles` |
| collection | `ansible-galaxy collection install -r requirements.yml -p collections`, `ansible-galaxy collection list` |

## 자주 쓰는 모듈 (EX294 "RHCSA 작업 자동화")

| 작업 | 모듈 |
|---|---|
| 패키지·리포 | `ansible.builtin.dnf`, `ansible.builtin.yum_repository`, `ansible.builtin.rpm_key` |
| 서비스 | `ansible.builtin.service`, `ansible.builtin.systemd_service` |
| 방화벽 | `ansible.posix.firewalld` |
| 파일·내용 | `file`, `copy`, `template`, `lineinfile`, `blockinfile`, `replace`, `fetch` |
| 스토리지 | `community.general.parted`, `community.general.lvg`, `community.general.lvol`, `community.general.filesystem`, `ansible.posix.mount` |
| 아카이브 | `community.general.archive`, `ansible.builtin.unarchive` |
| 예약 | `ansible.builtin.cron`, `ansible.posix.at` |
| 보안 | `ansible.posix.selinux`, `ansible.posix.seboolean`, `community.general.sefcontext`, `community.general.seport`, `ansible.posix.authorized_key` |
| 사용자 | `ansible.builtin.user`, `ansible.builtin.group` |
| 정보 | `ansible.builtin.setup`, `ansible.builtin.debug`, `ansible.builtin.stat` |
| RHEL System Roles | `redhat.rhel_system_roles.timesync`, `.selinux`, `.storage`, `.network`, `.firewall` |

## 제어 구조

```yaml
- name: 예제
  hosts: web
  vars:
    pkgs: [httpd, mod_ssl]
  tasks:
    - name: 루프
      ansible.builtin.dnf:
        name: "{{ item }}"
        state: present
      loop: "{{ pkgs }}"

    - name: 조건 (팩트 사용)
      ansible.builtin.debug:
        msg: "메모리 {{ ansible_facts['memtotal_mb'] }} MB"
      when: ansible_facts['memtotal_mb'] > 1024

    - name: 결과 저장
      ansible.builtin.command: /usr/bin/uptime
      register: up
      changed_when: false

    - name: 실패 처리
      block:
        - community.general.lvol: { vg: research, lv: data, size: 1500m }
      rescue:
        - ansible.builtin.debug: { msg: "크기 부족" }
        - community.general.lvol: { vg: research, lv: data, size: 800m }
      when: "'research' in ansible_facts['lvm']['vgs']"

    - name: 설정 변경 → 핸들러
      ansible.builtin.template: { src: httpd.conf.j2, dest: /etc/httpd/conf/httpd.conf }
      notify: restart httpd

  handlers:
    - name: restart httpd
      ansible.builtin.service: { name: httpd, state: restarted }
```

## 자주 망가지는 지점

| 증상 | 원인 |
|---|---|
| `UNREACHABLE` | SSH 키·사용자·호스트명, `ansible_host` |
| `Missing sudo password` / 권한 오류 | `become`, sudoers NOPASSWD |
| 엉뚱한 `ansible.cfg` 사용 | 현재 디렉터리 → `ANSIBLE_CONFIG` → `~/.ansible.cfg` → `/etc/ansible/ansible.cfg` 순서. `ansible --version`으로 확인 |
| `couldn't resolve module/action` | collection 미설치 또는 `collections_path` |
| YAML 오류 | 들여쓰기, `{{ }}`로 시작하는 값은 따옴표 |
| 매번 `changed` | `command`/`shell` 멱등성 |
| 핸들러가 안 돎 | 앞 task 실패로 중단 → `--force-handlers`, 또는 변경이 없었음 |

## K8s 노드에서는

- kubeadm 노드 준비(모듈·sysctl·swap·containerd·kubelet 설치)를 role로 만들어 두면 클러스터를 반복해서 다시 만들 수 있다 → 이 리포 [ansible/](../../ansible/README.md)의 `k8s_node_prep` role.
- `kubernetes.core` collection으로 클러스터 리소스도 관리할 수 있지만, CKA는 `kubectl` 손 작업이 기준이다.

## 관련

- [tracks/ex294](../../tracks/ex294/objectives.md)
- [ansible/](../../ansible/README.md)
