# EX294 치트시트

```ini
# ansible.cfg
[defaults]
inventory = ./inventory
remote_user = ansible
roles_path = ./roles
collections_path = ./collections
host_key_checking = False

[privilege_escalation]
become = True
```

```yaml
# ansible-navigator.yml
ansible-navigator:
  execution-environment:
    enabled: false        # 또는 image 지정
  mode: stdout
  playbook-artifact:
    enable: false
```

| 목적 | 명령 |
|---|---|
| 문서 | `ansible-doc -l \| grep x`, `ansible-doc ansible.builtin.lineinfile`, `ansible-navigator doc <mod> -m stdout` |
| ad-hoc | `ansible all -m ping`, `ansible web -m ansible.builtin.dnf -a "name=httpd state=present"` |
| 문법 검사 | `ansible-navigator run site.yml --syntax-check -m stdout` |
| 실행 | `ansible-navigator run site.yml -m stdout`, `ansible-playbook site.yml` |
| 팩트 | `ansible host -m setup -a 'filter=ansible_default_ipv4'` |
| role 뼈대 | `ansible-galaxy role init roles/x` |
| role/collection 설치 | `ansible-galaxy install -r requirements.yml -p roles`, `ansible-galaxy collection install -r requirements.yml -p collections` |
| vault | `ansible-vault create/edit/view/encrypt/rekey`, `--vault-password-file` |
| system roles | `dnf install rhel-system-roles` → `/usr/share/ansible/roles/rhel-system-roles.*` |

```yaml
# 자주 쓰는 패턴
- name: 실패 처리
  block:
    - ansible.builtin.command: /bin/false
  rescue:
    - ansible.builtin.debug: msg="실패 처리"
  always:
    - ansible.builtin.debug: msg="항상"

- ansible.builtin.command: cat /etc/redhat-release
  register: rel
  changed_when: false

- ansible.builtin.debug: var=rel.stdout
  when: ansible_facts['distribution_major_version'] | int >= 10

- ansible.builtin.template:
    src: hosts.j2
    dest: /etc/myhosts
# hosts.j2:
# {% for h in groups['all'] %}
# {{ hostvars[h]['ansible_facts']['default_ipv4']['address'] }} {{ hostvars[h]['ansible_facts']['fqdn'] }}
# {% endfor %}
```
