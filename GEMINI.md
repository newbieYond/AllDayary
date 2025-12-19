# GEMINI.md - AllDayary 프로젝트 가이드

이 문서는 **AllDayary (ALD)** iOS 프로젝트를 작업하는 AI 에이전트를 위한 핵심 컨텍스트와 지침을 제공합니다.

## 프로젝트 개요
**AllDayary**는 일상의 순간을 기록하고 캘린더 이벤트와 통합하여 관리하는 일기 애플리케이션입니다.
- **현재 단계:** Phase 1 (로컬 전용 MVP).
- **아키텍처:** 클린 아키텍처 (Domain, Data, Presentation).
- **상태 관리:** SwiftUI Observation (`@Observable`).
- **데이터 저장:** SwiftData (메타데이터) + 로컬 파일 시스템 (사진).
- **도구:** Tuist (프로젝트 생성), Mise (버전 관리).

## 빌드 및 실행
프로젝트 생명주기 관리를 위해 항상 다음 명령어를 사용하세요:

### 설정 및 생성
- `tuist install`: 외부 의존성을 해석합니다.
- `tuist generate`: Xcode 워크스페이스(`AllDayary.xcworkspace`)를 생성합니다. **`Project.swift`나 파일 구조가 변경될 때마다 실행하세요.**
- `open AllDayary.xcworkspace`: Xcode에서 프로젝트를 엽니다 (항상 워크스페이스를 사용하세요).

### 빌드 및 실행
- `tuist build AllDayary`: 메인 앱 타겟을 빌드합니다.
- `tuist run AllDayary`: 시뮬레이터 또는 기기에서 앱을 빌드하고 실행합니다.
- `tuist test AllDayary`: 유닛 테스트를 실행합니다.

### 유지관리
- `tuist clean`: 생성된 프로젝트 및 빌드 결과물을 제거합니다.
- `mise install`: `mise.toml`에 지정된 올바른 Tuist 버전(4.116.2)이 설치되었는지 확인합니다.

## 개발 컨벤션

### 1. 네이밍 및 스타일
- **접두어:** 커스텀 UI 컴포넌트에는 `ALD`를 사용하세요 (예: `ALDButton`, `ALDColors`).
- **상태 객체 네이밍:** 상태 객체는 `[기능명]Feature`, 뷰는 `[기능명]View`로 명명합니다.

### 2. 계층형 아키텍처 (Clean Architecture)
- **도메인 레이어 (`/Domain`):** 순수 Swift 코드. 엔티티(Entity), 유즈케이스(UseCase) 로직, 리포지토리 프로토콜을 포함합니다. Foundation 외의 프레임워크 의존성을 배제합니다.
- **데이터 레이어 (`/Data`):** 리포지토리 프로토콜의 구현체. SwiftData `@Model` 엔티티(`/Models`), 데이터 소스(DataSource), 리포지토리 구현을 포함합니다.
- **프레젠테이션 레이어 (`/Presentation`):** SwiftUI 뷰와 `@Observable` 상태 객체.
    - `/Features`: 기능별 상태 객체와 뷰.
    - `/Theme`: 디자인 시스템 (Colors, Fonts, Spacing, Icons).
    - `/Common`: 공용 UI 컴포넌트.

### 3. 동시성 및 SwiftData
- **MainActor:** `SwiftDataManager` 및 SwiftData 작업은 `@MainActor`에 격리되어야 합니다.
- **리포지토리 패턴:** 리포지토리는 비동기 도메인 레이어와 `@MainActor` 데이터 레이어 사이의 가교 역할을 합니다.
- **규칙:** `MainActor.run { }` 블록 내부에서 비동기(async) 함수를 호출하지 마세요. 필요한 경우 작업을 별도의 MainActor 블록으로 분리하세요.

### 4. 사진 저장 전략
- 메인 데이터(캡션, 순서, 날짜 등)는 **SwiftData**에 저장됩니다.
- 실제 이미지 데이터는 **로컬 파일 시스템**(`Documents/Photos/`)에 저장됩니다.
- 파일 관련 작업은 `FileStorageManager.swift`를 참조하세요.

## 핵심 파일
- `Project.swift`: Tuist 프로젝트 정의 및 Info.plist 설정.
- `AllDayaryApp.swift`: 앱 진입점 및 의존성 주입(DI) 설정.
- `RootFeature.swift`: 메인 네비게이션 및 인증 코디네이터.
- `ImplementationPlan.md`: 상세 로드맵 및 아키텍처 결정 사항.
- `CLAUDE.md`: 구현 규칙 및 빌드 명령어 요약.

## 현재 작업 현황 (Phase 1)
- [x] Step 1-6: 핵심 인프라 구축, Mock 인증, 루트 네비게이션 완료.
- [ ] Step 7: **DiaryListFeature** - 목록 뷰 및 리포지토리 연동 구현 예정.
- [ ] Step 8: **DiaryDetailFeature** - 상세 보기 기능 구현 예정.
- [ ] Step 9: **DiaryEditorFeature** - 사진 선택 및 캡션 작성이 포함된 생성/수정 기능 구현 예정.
