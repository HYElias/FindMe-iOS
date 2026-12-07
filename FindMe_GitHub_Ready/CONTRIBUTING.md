# 개발 및 테스트 메모

이 저장소는 FindMe iOS 학습 프로젝트입니다.

## 변경 전 확인
- Xcode 15.2 및 iOS 17 이상에서 빌드되는지 확인
- 새로운 Swift 파일을 추가했다면 Xcode Target Membership과 Compile Sources 확인
- SwiftData 모델 변경 시 기존 기록 보존 여부 검토
- 직접 추가한 장소의 수정·삭제 및 저장 기능 회귀 테스트
- 탐색 중단·재개, 실패 후 재추천, 발견 기록 저장 동작 확인
- 알림 권한 거부 시 앱이 정상 작동하는지 확인

## 업로드 금지
- `.env`, 계정·인증 정보, Signing 인증서, 개인 기기 데이터
- 개인 생활 동선과 기록이 드러나는 실제 스크린샷
- `DerivedData`, `build`, `.xcuserdata` 등 로컬 산출물
