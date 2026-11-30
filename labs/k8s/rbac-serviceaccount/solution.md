# 풀이: rbac-serviceaccount

```bash
k -n lab-rbac create sa reader
k -n lab-rbac create role app-reader --verb=get,list,watch --resource=pods,deployments.apps
k -n lab-rbac create rolebinding app-reader-binding --role=app-reader --serviceaccount=lab-rbac:reader
k create clusterrole node-lister --verb=list --resource=nodes
k create clusterrolebinding node-lister-reader --clusterrole=node-lister --serviceaccount=lab-rbac:reader

k -n lab-rbac create deploy viewer --image=bitnami/kubectl -- sleep infinity
k -n lab-rbac set serviceaccount deploy viewer reader

k auth can-i list pods -n lab-rbac --as=system:serviceaccount:lab-rbac:reader      # yes
k auth can-i delete pods -n lab-rbac --as=system:serviceaccount:lab-rbac:reader    # no
k auth can-i --list -n lab-rbac --as=system:serviceaccount:lab-rbac:reader
```

## 포인트

- `--resource=deployments`만 쓰면 apiGroups가 자동으로 `apps`가 된다. YAML로 쓸 때는 `apiGroups: ["apps"]`를 직접 적어야 한다 (Pod는 `""`).
- `--serviceaccount=<ns>:<name>` 형식. `--user`와 헷갈리지 말 것.
- ClusterRole을 **RoleBinding**으로 묶으면 그 네임스페이스에서만 유효하다.
- `--as=system:serviceaccount:<ns>:<sa>` 로 권한을 검증하는 습관.
