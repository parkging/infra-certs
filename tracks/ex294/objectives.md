# EX294 출제 범위 — Red Hat Certified Advanced System Administrator in Ansible

> 기준: 공식 페이지 "Objectives listed for this exam are based on the most recent Red Hat product version available" → 현재 **RHEL 10** 기준으로 본다.
> RHEL 10 전용 페이지(URL ...-enterprise-linux-10)는 2026-11-30 기준 404. 아래는 현행 공식 페이지 목록. 확인일: 2026-11-30
> 원문: https://www.redhat.com/en/services/training/ex294-red-hat-certified-engineer-rhce-exam-red-hat-enterprise-linux-9

## 1. RHCSA 작업 수행 능력 (EX200 범위 전체) → [ex200](../ex200/objectives.md)
- [ ] 필수 도구, 시스템 운영, 로컬 스토리지, 파일시스템, 배포·유지보수, 사용자·그룹, 보안
- [ ] 간단한 셸 스크립트 분석

## 2. Ansible 핵심 구성요소
- [ ] inventory, module, variable, fact, loop, conditional, play
- [ ] 작업 실패 처리, playbook, 설정 파일, role
- [ ] 제공된 문서 활용 (ansible-doc, ansible-navigator doc)
  - 개념: [concepts/automation](../../concepts/automation/README.md)

## 3. Ansible 구성
- [ ] ansible.cfg 작성
- [ ] ansible-navigator.yml 작성
- [ ] 정적 inventory 파일, 호스트 그룹 정의

## 4~7. 매니지드 노드
- [ ] 매니지드 노드 구성
- [ ] SSH 키 생성·배포
- [ ] 권한 상승(become) 구성
- [ ] 매니지드 노드에 파일 배포

## 8. 플레이북 실행
- [ ] ansible-navigator, ansible-playbook으로 실행
- [ ] 컬렉션에서 모듈 찾기
- [ ] inventory 생성과 실행 환경 구성

## 9. 기본 Git
- [ ] 리포지토리 clone
- [ ] 파일 추가·커밋·푸시

## 10. VS Code 작업
- [ ] VS Code로 플레이북 작성 후 Git에 푸시
- [ ] VS Code에서 ansible-navigator 구성
- [ ] dev container 안에서 플레이북 실행

## 11. 플레이·플레이북 작성
- [ ] 자주 쓰는 모듈 사용
- [ ] 명령 결과를 변수로 저장 (register)
- [ ] 조건으로 플레이 실행 제어
- [ ] 오류 처리 (block/rescue, ignore_errors, failed_when)
- [ ] 원하는 최종 상태를 만드는 플레이북
  - 예제: [ansible/roles](../../ansible/README.md)

## 12. Role과 Content Collection
- [ ] role 생성·사용
- [ ] role 설치 (Galaxy, requirements.yml)
- [ ] Content Collection 설치
- [ ] 컬렉션의 role·모듈 등 활용

## 13. RHCSA 작업을 모듈로 자동화
- [ ] 패키지·리포지토리 · 서비스 · 방화벽 규칙
- [ ] 파일시스템 · 스토리지 장치 · 파일 내용
- [ ] 아카이브 · 작업 예약 · 보안 · 사용자·그룹

## 14. 콘텐츠 관리
- [ ] Jinja2 템플릿으로 파일 생성
- [ ] Ansible Vault로 민감 정보 보호

> 실습 아이디어: `labs/*/setup.sh`들을 `ansible/roles/`로 재작성 → [ansible/](../../ansible/README.md)
> 9·10번(Git, VS Code dev container)은 이 리포 자체로 연습하면 된다.
