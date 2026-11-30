# infra-certs

CKA → RHCSA(EX200) → RHCE(EX294) → EX342 → EX442 순서로 준비하는 학습 리포.

- 진행 순서와 시험 간 연결 논리: [roadmap.md](roadmap.md)
- 리포 사용법: 아래 "구조" 참고

## 진행 현황

| 순서 | 시험 | 범위 기준 버전 | 진도 | 목표 응시일 | 결과 |
|---|---|---|---|---|---|
| 1 | [CKA](tracks/cka/objectives.md) | Kubernetes v1.3x (2025 개편 범위) | 0% | | |
| 2 | [EX200 RHCSA](tracks/ex200/objectives.md) | RHEL 10 | 0% | | |
| 3 | [EX294 RHCE](tracks/ex294/objectives.md) | RHEL 10 (최신 버전 기준) | 0% | | |
| 4 | [EX342](tracks/ex342/objectives.md) | RHEL 10.2 | 0% | | |
| 5 | [EX442](tracks/ex442/objectives.md) | RHEL 10 | 0% | | |

## 구조

```
tracks/<시험>/      시험별: 출제 범위(objectives.md), 치트시트, 직접 만든 모의 문제
concepts/<주제>/    주제별: 동작 원리 정리. 시험이 달라도 같은 개념은 여기 한 곳에만
labs/<주제>/<실습>/ 실습: setup → break → (직접 해결) → verify
ansible/            EX294 이후 lab 환경을 Ansible로 재구성
journal/            날짜별 학습 로그
scripts/            보조 스크립트 (new-lab.sh, check-links.py)
docs/backlog.md     아직 채우지 못한 것 목록
```

### 연결 규칙

- `tracks/*/objectives.md`의 각 항목은 관련 `concepts/`, `labs/` 문서로 링크한다.
- `concepts/` 문서 끝에는 **"K8s 노드에서는"** 섹션을 두어 CKA와의 접점을 적는다.
- 새 실습은 `scripts/new-lab.sh <주제> <이름>`으로 만든다.
- PR마다 CI가 shellcheck, 상대 링크, Ansible 문법을 검사한다 (`.github/workflows/lint.yml`).

## 주의

- Red Hat·CNCF 시험은 NDA 대상이다. 실제 출제 문제를 복원·공유하지 않는다. `mock-exams/`에는 직접 만든 문제만 둔다.
- `solution.md`는 먼저 직접 풀어본 뒤에 연다.
