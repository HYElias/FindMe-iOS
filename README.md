# FindMe 🔎

**분실물의 마지막 사용 상황을 정리하고, 확인할 장소를 추천해 주는 iOS 앱**  
SwiftUI · SwiftData · iOS 17+ · Xcode 15.2 기반 프로젝트

## 프로젝트 소개

물건을 어디에 두었는지 기억나지 않을 때, FindMe는 마지막 사용 장소와 행동을 단계적으로 질문하고 탐색 후보를 정리합니다. 확인한 장소를 체크하고 발견 결과를 기록하여 다음 탐색에 참고할 수 있습니다. 물건을 사전에 등록하지 않아도 탐색을 시작할 수 있습니다.

## 발표자료

- [FindMe 발표 슬라이드 다운로드 (PPTX)](docs/FindMe_%EB%B0%9C%ED%91%9C%EC%9E%90%EB%A3%8C%281%29.pptx)

## 앱 시연 영상

[▶ FindMe 플레이 영상 보기 (MP4)](docs/demo/FindMe-demo.mp4)

> GitHub에서 영상을 열거나 다운로드해서 전체 탐색 흐름을 확인할 수 있습니다.

## 실제 앱 화면

| 홈 화면 | 상황별 맞춤 질문 | 추천 장소 |
|:---:|:---:|:---:|
| <img src="docs/screenshots/01-home.png" width="250" alt="FindMe 홈 화면"> | <img src="docs/screenshots/02-interview.png" width="250" alt="상황별 맞춤 질문 화면"> | <img src="docs/screenshots/03-recommendations.png" width="250" alt="장소 추천 화면"> |
| **추가 탐색** | **물건 등록** | **내 물건 목록** |
| <img src="docs/screenshots/04-retry-search.png" width="250" alt="추가 탐색 및 재추천 화면"> | <img src="docs/screenshots/05-saved-item-form.png" width="250" alt="물건 등록 화면"> | <img src="docs/screenshots/06-saved-items.png" width="250" alt="등록된 물건 목록 화면"> |
| **탐색 기록** | **통계** | **예방 알림** |
| <img src="docs/screenshots/07-history.png" width="250" alt="탐색 기록 화면"> | <img src="docs/screenshots/08-statistics.png" width="250" alt="통계 화면"> | <img src="docs/screenshots/09-reminders.png" width="250" alt="예방 알림 설정 화면"> |

## 주요 기능

| 기능 | 설명 |
| --- | --- |
| 상황별 맞춤 질문 | 이어폰, 지갑, 열쇠, 휴대폰, 가방 등 물건 종류와 이전 단서에 따라 질문 분기 |
| 탐색 장소 추천 | 입력한 단서 및 기존 발견 이력을 바탕으로 후보와 추천 근거 표시 |
| 장소 직접 관리 | 후보 장소 추가, 직접 추가한 장소 수정·삭제, 확인 상태 관리 |
| 탐색 실패 시 재추천 | 추가 단서를 입력하고 기존 후보와 겹치지 않는 장소를 더 추천 |
| 탐색 이어하기 | 진행 중인 탐색과 장소별 확인 상태 저장 |
| 내 물건 | 자주 잃어버리는 물건의 이름, 특징, 사진, 평소 보관 장소 등록 |
| 기록·통계 | 발견 이력 조회, 물건/장소별 통계, 평균 탐색 소요 시간 그래프 |
| 예방 알림 | 매일 소지품 확인 알림과 테스트 알림 (사용자 권한 필요) |

## 기술 스택

- **Swift / SwiftUI** — 인터페이스
- **SwiftData** — 기기 내부 기록 저장
- **Swift Charts** — 통계 시각화
- **PhotosUI** — 물건 사진 선택
- **UserNotifications** — 선택적 알림

서버, 로그인, 외부 패키지, API 키 없이 동작하도록 설계했습니다.

## 실행 방법

1. macOS에서 **Xcode 15.2**를 실행합니다.
2. 저장소의 [`FindMe.xcodeproj`](FindMe.xcodeproj)를 엽니다.
3. iOS 17 이상을 지원하는 iPhone Simulator를 선택합니다.
4. **Product > Run** (`⌘R`)을 실행합니다.
5. 실기기 실행 시 **Signing & Capabilities**에서 개발 팀과 Bundle Identifier를 설정해야 할 수 있습니다.

> `Product > Build` (`⌘B`)는 빌드만 수행하고 시뮬레이터에서 앱을 실행하지 않습니다. 첫 시뮬레이터 부팅은 별도로 확인하세요.

## 사용 예시 — 무선 이어폰

1. 홈에서 잃어버린 물건에 **무선 이어폰**을 입력합니다.
2. 질문에 **“어젯밤 침대에서 음악을 듣다가 잠들었어.”** 등으로 답합니다.
3. 베개 아래, 침대 주변, 옷 주머니 등 추천 장소를 확인합니다.
4. 확인한 장소는 **없어요**로 표시하고 필요한 장소를 직접 추가합니다.
5. 전부 확인해도 못 찾으면 추가 질문을 통해 재추천을 받습니다.
6. 발견 시 실제 위치를 저장하면 기록 및 통계에 반영됩니다.

## 프로젝트 구조

```text
FindMe/
├── FindMe.xcodeproj/         # Xcode 프로젝트
├── FindMe/
│   ├── FindMeApp.swift       # 앱 진입점
│   ├── Models/               # 탐색/등록 물건 데이터
│   ├── Services/             # 질문·추천·재추천·알림 로직
│   └── Views/                # 홈, 인터뷰, 탐색, 기록, 통계 등 화면
├── docs/
│   ├── FindMe_2_5_사용설명서.pdf
│   ├── demo/FindMe-demo.mp4
│   └── screenshots/             # 실제 앱 화면 9장
├── .gitignore
└── README.md
```

## 사용 설명서

자세한 앱 소개, 기능 설명, 예시 사용 흐름 및 화면 구성 그림은 [한국어 PDF 사용 설명서](docs/FindMe_2_5_사용설명서.pdf)를 참고하세요.

## 데이터 및 개인정보

- 입력한 분실 상황·발견 기록·등록 물건 정보는 SwiftData를 통해 로컬에 저장합니다.
- 물건 사진과 생활 습관 관련 정보가 포함될 수 있으므로 **실제 개인 데이터나 시뮬레이터 데이터 파일은 GitHub에 업로드하지 마세요.**
- 알림 기능은 iOS 알림 권한을 요구합니다.
- 앱 삭제나 시뮬레이터 초기화 시 기록이 사라질 수 있습니다. 기존 버전에서의 자동 데이터 이전은 별도 검증이 필요합니다.

## 제약 및 검증 상태

- 추천 점수는 확률이나 실시간 위치 측정값이 아닌 **탐색 우선순위**입니다.
- 규칙 기반 인터뷰를 사용하며 **생성형 AI API는 포함하지 않습니다**.
- 프로젝트 소스 구성과 기본 로직은 점검했으나, 이 배포본의 **실제 Xcode 빌드·시뮬레이터 실행 성공을 보증하지 않습니다**.
- `docs/screenshots/`와 `docs/demo/`에 실제 시연 자료를 수록했습니다. 개인정보 노출 여부는 공개 전 별도 검토가 필요합니다.

## 향후 개선

- 재추천 정확도에 대한 사용자 테스트
- SwiftData 모델 변경 시 마이그레이션 검증
- 접근성 및 한국어 입력 경험 개선
- 규칙 기반 추천 평가와 UI 테스트 추가

## 라이선스

라이선스는 아직 지정하지 않았습니다.
