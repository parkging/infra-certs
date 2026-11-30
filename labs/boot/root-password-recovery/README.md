# root-password-recovery

- 주제: boot, selinux
- 종류: 트러블슈팅 (재부팅·GRUB 조작 → VM 콘솔 필요)
- 대상: RHEL 10 계열 VM 1대
- 관련 시험: EX200, EX342
- 제한 시간: 10분

> 실행 전 VM 스냅샷 권장. 일반 사용자 계정과 sudo가 막히므로 콘솔로만 복구 가능하다.

## 시나리오

root 비밀번호를 아는 사람이 퇴사했다. sudo 권한도 없는 상태다.

## 진행

```bash
sudo ./setup.sh
sudo ./break.sh     # root 비밀번호를 무작위로 바꾸고, 실행한 사용자의 sudo 권한을 임시로 막는다
# → 콘솔에서 재부팅, GRUB 개입으로 복구
sudo ./verify.sh    # 복구 후 (sudo가 되돌아온 뒤)
```

## 요구사항

- root 비밀번호를 `Lab-Root-2026!` 으로 설정
- `break.sh`가 막은 sudo 권한 복구: `/etc/sudoers.d/zz-lab-deny` 삭제
- SELinux enforcing 유지, `/etc/shadow`의 라벨이 올바를 것
