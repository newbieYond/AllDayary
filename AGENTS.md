# 저장소 가이드라인

## 프로젝트 구조 및 모듈 구성

`AllDayary/`에는 iOS 앱 소스가 있습니다. 비즈니스 규칙은 `Domain/`(엔티티, 유스케이스, 리포지토리 프로토콜), 저장소 구현은 `Data/`(SwiftData 모델, 리포지토리, 데이터 소스), SwiftUI 화면과 `@Observable` 상태 객체는 `Presentation/`에 둡니다. 기능별 상태 객체와 뷰는 `Presentation/Features/<기능>/`에 함께 배치하고, 공용 UI는 `Presentation/Common/`, 디자인 토큰은 `Presentation/Theme/`에 둡니다. 에셋과 지역화 리소스는 `AllDayary/Resources/`, 단위 테스트는 `AllDayaryTests/`에 둡니다.

프로젝트는 Tuist로 생성됩니다. 생성된 Xcode 프로젝트 파일이 아니라 `Project.swift`, `Tuist.swift`, `Tuist/ProjectDescriptionHelpers/`를 수정하세요.

## 빌드, 테스트 및 개발 명령어

- `mise install` — 저장소에서 고정한 도구 버전을 설치합니다.
- `tuist install` — 외부 패키지를 해석합니다.
- `tuist generate` — 매니페스트나 소스 구조 변경 후 `AllDayary.xcworkspace`를 다시 생성합니다. 에이전트가 파일을 추가·이동·삭제하거나 Tuist 매니페스트를 수정한 경우, 작업 완료 전 반드시 이 명령을 실행합니다.
- `tuist build AllDayary` — 앱 타깃을 빌드합니다.
- `tuist test AllDayary` — 단위 테스트를 실행합니다.
- `tuist run AllDayary` — 설정된 시뮬레이터 또는 기기에서 빌드·실행합니다.
- `tuist clean` — 필요 시 생성물과 빌드 결과를 정리합니다.

Xcode에서는 `.xcodeproj`가 아닌 `AllDayary.xcworkspace`를 여세요.

## 코딩 스타일 및 네이밍 규칙

Swift 6 언어 모드와 표준 네 칸 들여쓰기를 사용합니다. 타입은 `UpperCamelCase`, 멤버는 `lowerCamelCase`로 작성합니다. 상태 객체와 뷰는 `<기능>Feature`, `<기능>View`로 명명합니다(예: `DiaryEditorFeature`, `DiaryEditorView`). 재사용 UI와 디자인 토큰에는 `ALD` 접두어를 사용합니다(예: `ALDButton`, `ALDColors`). 포매터나 린터는 아직 설정되지 않았으므로 주변 코드 스타일을 따르세요.

문서, 사용자 노출 문구, 코드 주석은 반드시 한국어로 작성합니다. 코드 식별자와 Apple API 명칭은 기존 Swift 관례를 유지합니다.

Clean Architecture 경계를 지키세요. `Domain`은 프레임워크에 독립적으로 유지하고 `Data`가 Domain 프로토콜을 구현합니다. SwiftData 작업은 메인 액터에 격리되므로 `MainActor.run` 안에서 비동기 함수를 호출하지 마세요.

## 아키텍처 및 데이터 처리

서버 없는 Phase 1 MVP입니다. `@Observable`과 Mock 인증을 사용합니다. 사진 메타데이터는 SwiftData, 파일은 `Documents/Photos/`에 저장합니다. 이미지 파일은 `FileStorageManager`로만 다루며 저장 시 긴 변을 2048px, JPEG 품질 0.8로 압축합니다. 저장소 프로토콜은 Feature 생성자로 주입하세요. 색상·글꼴·간격·SF Symbols는 `Presentation/Theme/`의 `ALD*` 토큰을 사용합니다.

## 테스트 지침

`AllDayaryTests/`에 소스 레이어 또는 기능과 대응하는 XCTest를 추가합니다. 테스트는 `testSaveDiaryPersistsPhotos()`처럼 동작을 나타내는 이름을 사용하고, 상태 객체의 비동기 동작과 화면 전이를 검증합니다. 제출 전 `tuist test AllDayary`를 실행하세요. 새 상태 객체, 영속성 동작, 버그 수정에는 가능한 범위에서 회귀 테스트를 추가합니다.

## 커밋 및 풀 리퀘스트 지침

기존 Conventional Commit 형식인 `feat:`, `fix:`, `docs:`, `chore:`를 따르고, 뒤에는 짧은 명령형 요약을 씁니다(예: `fix: 사진 캡션 수정 시 보존`). 커밋은 하나의 목적에 집중합니다. 풀 리퀘스트에는 사용자 영향, 실행한 테스트, 관련 이슈를 적고 UI 변경에는 시뮬레이터 스크린샷을 포함하세요. 매니페스트, 권한, 마이그레이션 변경은 명확히 표시합니다.
