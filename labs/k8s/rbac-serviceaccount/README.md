# rbac-serviceaccount

- 주제: kubernetes
- 종류: 구성
- 대상: kubectl (클러스터 관리자 권한)
- 관련 시험: CKA
- 제한 시간: 10분

```bash
./setup.sh    # 네임스페이스 lab-rbac 생성
```

## 요구사항

1. 네임스페이스 `lab-rbac`에 ServiceAccount `reader`.
2. `reader`는 `lab-rbac` 안에서 Pod와 Deployment를 **get, list, watch**만 할 수 있다 (Role `app-reader` + RoleBinding `app-reader-binding`).
3. `reader`는 클러스터 전체의 Node를 **list**할 수 있다 (ClusterRole `node-lister` + ClusterRoleBinding `node-lister-reader`).
4. 그 외 권한은 없다 (Pod 삭제, Secret 조회, 다른 네임스페이스 Pod 조회 불가).
5. Deployment `lab-rbac/viewer`(image `bitnami/kubectl` 등 아무거나)의 Pod가 `reader` ServiceAccount로 실행된다.
