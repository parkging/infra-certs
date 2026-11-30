# autofs-nfs

- 주제: storage
- 종류: 구성
- 대상: RHEL 10 계열 VM 1대 (같은 VM이 NFS 서버 겸 클라이언트)
- 관련 시험: EX200
- 제한 시간: 15분

```bash
sudo ./setup.sh   # 이 VM에 NFS 서버를 띄우고 /srv/nfs/home/{u1,u2} 를 export
```

실제 시험에서는 NFS 서버가 별도 호스트다. 여기서는 `localhost`가 그 역할을 한다.

## 요구사항

1. `/rhome/<이름>`에 접근하면 `localhost:/srv/nfs/home/<이름>`이 **자동으로** 마운트된다 (와일드카드 맵 하나로 u1, u2 모두).
2. 읽기/쓰기 가능.
3. `/etc/fstab`에 등록하지 않는다.
4. 재부팅 후에도 동작한다.
5. 추가로 `/mnt/nfs-share`에 `localhost:/srv/nfs/share`를 **fstab으로** 영구 마운트한다 (네트워크 파일시스템 옵션 고려).
