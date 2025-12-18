# AllDayary iOS App - Phase 1 Implementation Plan

## 프로젝트 개요

**AllDayary**는 일상의 순간을 기록하고 캘린더와 통합하여 관리하는 일기 애플리케이션입니다.

### 기술 스택
- **언어**: Swift
- **UI 프레임워크**: SwiftUI
- **빌드 도구**: Tuist
- **아키텍처**: Clean Architecture
- **상태 관리**: TCA (The Composable Architecture)
- **데이터 저장**: SwiftData (로컬 영속성)
- **사진 저장**: 로컬 파일 시스템
- **인증**: Mock 인증 (단순 버튼 클릭)

---

## Phase 1 범위 (MVP)

Phase 1은 서버 연동 없이 로컬에서 작동하는 기본적인 일기 앱 구현에 집중합니다.

### 포함 기능
- ✅ Mock 로그인 (버튼 클릭으로 샘플 계정 로그인)
- ✅ 일기 리스트 뷰 (시간순 정렬)
- ✅ 일기 작성 기능
- ✅ 일기 수정 기능
- ✅ 일기 보기 화면
- ✅ 일기 삭제 기능
- ✅ 사진 업로드 및 개별 캡션 작성
- ✅ SwiftData를 통한 데이터 영속성
- ✅ 로컬 파일 시스템에 사진 저장

### 제외 기능 (Phase 2+)
- ❌ 캘린더 뷰 (월간 달력 UI)
- ❌ iOS 캘린더 연동 (EventKit)
- ❌ 위치 정보 (CoreLocation)
- ❌ 날씨 정보 (WeatherKit)
- ❌ Firebase 연동

---

## 아키텍처 설계

### Clean Architecture 레이어 구조

```
┌─────────────────────────────────────────┐
│         Presentation Layer              │
│    (SwiftUI Views + TCA Features)       │
│  - Views, Reducers, View Models         │
└──────────────┬──────────────────────────┘
               │ Dependencies (Protocols)
┌──────────────┴──────────────────────────┐
│         Domain Layer                    │
│    (Business Logic - Pure Swift)        │
│  - Entities, Use Cases, Protocols       │
└──────────────┬──────────────────────────┘
               │ Implementation
┌──────────────┴──────────────────────────┐
│         Data Layer                      │
│    (Data Access & Storage)              │
│  - Repositories, SwiftData, FileSystem  │
└─────────────────────────────────────────┘
```

### 핵심 설계 원칙

1. **단방향 데이터 플로우 (TCA)**
   - User Action → TCA Action → Reducer → State Update → View Re-render

2. **의존성 역전 (Dependency Inversion)**
   - Domain은 Data에 의존하지 않음
   - Data는 Domain의 프로토콜을 구현

3. **관심사 분리 (Separation of Concerns)**
   - 각 레이어는 명확한 책임을 가짐
   - 레이어 간 통신은 프로토콜을 통해서만

---

## 프로젝트 구조

### 디렉토리 트리

```
AllDayary/
├── Tuist/
│   ├── Config.swift
│   └── ProjectDescriptionHelpers/
│       └── Project+Templates.swift
├── Project.swift                         # Tuist 프로젝트 정의
├── Workspace.swift                       # Workspace 정의
│
├── AllDayary/                           # Main App Target
│   ├── App/
│   │   ├── AllDayaryApp.swift          # App entry point
│   │   └── AppDelegate.swift           # Lifecycle
│   │
│   ├── Domain/                          # 비즈니스 로직 (Pure Swift)
│   │   ├── Entities/
│   │   │   ├── Diary.swift            # 일기 도메인 모델
│   │   │   ├── Photo.swift            # 사진 도메인 모델
│   │   │   └── User.swift             # 사용자 도메인 모델
│   │   ├── UseCases/
│   │   │   ├── DiaryUseCases.swift    # 일기 비즈니스 로직
│   │   │   └── AuthUseCases.swift     # 인증 비즈니스 로직
│   │   └── RepositoryInterfaces/
│   │       ├── DiaryRepositoryProtocol.swift
│   │       ├── AuthRepositoryProtocol.swift
│   │       └── PhotoStorageProtocol.swift
│   │
│   ├── Data/                            # 데이터 접근 레이어
│   │   ├── Repositories/
│   │   │   ├── DiaryRepository.swift   # SwiftData 구현
│   │   │   └── AuthRepository.swift    # Mock 인증 구현
│   │   ├── DataSources/
│   │   │   ├── Local/
│   │   │   │   ├── SwiftDataManager.swift
│   │   │   │   └── FileStorageManager.swift
│   │   │   └── Mock/
│   │   │       └── MockAuthDataSource.swift
│   │   └── Models/
│   │       ├── DiaryEntity.swift       # @Model (SwiftData)
│   │       └── PhotoEntity.swift       # @Model (SwiftData)
│   │
│   ├── Presentation/                    # UI 레이어 (TCA)
│   │   ├── Common/
│   │   │   ├── Views/
│   │   │   │   ├── ALDButton.swift
│   │   │   │   ├── ALDTextField.swift
│   │   │   │   ├── PhotoCaptionCard.swift
│   │   │   │   ├── LoadingView.swift
│   │   │   │   └── EmptyStateView.swift
│   │   │   └── Extensions/
│   │   │       ├── View+Extensions.swift
│   │   │       ├── Date+Extensions.swift
│   │   │       └── Color+Extensions.swift
│   │   │
│   │   ├── Features/                    # TCA Features
│   │   │   ├── Root/
│   │   │   │   ├── RootFeature.swift   # 앱 레벨 네비게이션
│   │   │   │   └── RootView.swift
│   │   │   ├── Auth/
│   │   │   │   ├── LoginFeature.swift
│   │   │   │   └── LoginView.swift
│   │   │   ├── DiaryList/
│   │   │   │   ├── DiaryListFeature.swift
│   │   │   │   ├── DiaryListView.swift
│   │   │   │   └── Components/
│   │   │   │       └── DiaryRowView.swift
│   │   │   ├── DiaryDetail/
│   │   │   │   ├── DiaryDetailFeature.swift
│   │   │   │   ├── DiaryDetailView.swift
│   │   │   │   └── Components/
│   │   │   │       ├── DiaryHeaderView.swift
│   │   │   │       ├── DiaryContentView.swift
│   │   │   │       └── PhotoGalleryView.swift
│   │   │   └── DiaryEditor/
│   │   │       ├── DiaryEditorFeature.swift
│   │   │       ├── DiaryEditorView.swift
│   │   │       └── Components/
│   │   │           ├── DatePickerSection.swift
│   │   │           ├── ContentEditorSection.swift
│   │   │           └── PhotoPickerSection.swift
│   │   │
│   │   └── Theme/
│   │       ├── ALDColors.swift
│   │       ├── ALDFonts.swift
│   │       ├── ALDSpacing.swift
│   │       └── ALDIcons.swift
│   │
│   └── Resources/
│       ├── Assets.xcassets/
│       │   ├── AppIcon.appiconset/
│       │   └── Colors/
│       ├── Localizable.strings
│       ├── Localizable-ko.strings
│       └── Info.plist
│
├── AllDayaryTests/                      # Unit Tests
│   ├── Domain/
│   ├── Data/
│   └── Presentation/
│
└── AllDayaryUITests/                    # UI Tests
    └── DiaryFlowUITests.swift
```

---

## 핵심 구현 내용

### 1. SwiftData 모델 정의

#### DiaryEntity (SwiftData)
```swift
@Model
final class DiaryEntity {
    @Attribute(.unique) var id: UUID
    var date: Date
    var content: String
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade) var photos: [PhotoEntity]

    init(id: UUID, date: Date, content: String, photos: [PhotoEntity] = []) {
        self.id = id
        self.date = date
        self.content = content
        self.photos = photos
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
```

#### PhotoEntity (SwiftData)
```swift
@Model
final class PhotoEntity {
    @Attribute(.unique) var id: UUID
    var fileName: String  // 로컬 파일 참조
    var caption: String
    var order: Int
    var createdAt: Date

    var diary: DiaryEntity?

    init(id: UUID, fileName: String, caption: String, order: Int) {
        self.id = id
        self.fileName = fileName
        self.caption = caption
        self.order = order
        self.createdAt = Date()
    }
}
```

#### Domain Entity (Clean)
```swift
struct Diary: Identifiable, Equatable {
    let id: UUID
    var date: Date
    var content: String
    var photos: [Photo]
    let createdAt: Date
    var updatedAt: Date
}

struct Photo: Identifiable, Equatable {
    let id: UUID
    var imageData: Data?
    var caption: String
    var order: Int
}
```

### 2. TCA Feature 구조

#### RootFeature (네비게이션 코디네이터)
```swift
struct RootFeature: Reducer {
    struct State {
        var isAuthenticated: Bool = false
        var path = StackState<Path.State>()
        var diaryList: DiaryListFeature.State?
    }

    enum Action {
        case path(StackAction<Path.State, Path.Action>)
        case login(LoginFeature.Action)
        case diaryList(DiaryListFeature.Action)
    }

    @Reducer
    struct Path {
        enum State {
            case diaryDetail(DiaryDetailFeature.State)
            case diaryEditor(DiaryEditorFeature.State)
        }
        enum Action {
            case diaryDetail(DiaryDetailFeature.Action)
            case diaryEditor(DiaryEditorFeature.Action)
        }
    }
}
```

#### DiaryListFeature (리스트 화면)
```swift
struct DiaryListFeature: Reducer {
    struct State: Equatable {
        var diaries: IdentifiedArrayOf<Diary> = []
        var isLoading: Bool = false
        var error: String?
    }

    enum Action: Equatable {
        case onAppear
        case loadDiaries
        case diariesLoaded(TaskResult<[Diary]>)
        case createDiaryTapped
        case diaryTapped(Diary)
        case deleteDiary(UUID)
        case diaryDeleted(TaskResult<UUID>)
    }

    @Dependency(\.diaryRepository) var diaryRepository

    var body: some ReducerOf<Self> { /* ... */ }
}
```

#### DiaryEditorFeature (작성/수정 화면)
```swift
struct DiaryEditorFeature: Reducer {
    struct State: Equatable {
        var diary: Diary?
        var date: Date = Date()
        var content: String = ""
        var photos: IdentifiedArrayOf<Photo> = []
        var isEditing: Bool
        var isSaving: Bool = false

        var isValid: Bool {
            !content.isEmpty
        }
    }

    enum Action: Equatable {
        case dateChanged(Date)
        case contentChanged(String)
        case photosSelected([PhotosPickerItem])
        case updatePhotoCaption(UUID, String)
        case deletePhoto(UUID)
        case saveTapped
        case diarySaved(TaskResult<Diary>)
    }
}
```

### 3. Repository Pattern

#### DiaryRepositoryProtocol (Domain Layer)
```swift
protocol DiaryRepositoryProtocol {
    func fetchAllDiaries() async throws -> [Diary]
    func fetchDiary(id: UUID) async throws -> Diary?
    func saveDiary(_ diary: Diary) async throws
    func deleteDiary(id: UUID) async throws
}
```

#### DiaryRepository (Data Layer)
```swift
final class DiaryRepository: DiaryRepositoryProtocol {
    private let swiftDataManager: SwiftDataManager
    private let fileStorageManager: FileStorageManager

    func saveDiary(_ diary: Diary) async throws {
        // 1. 사진을 로컬 파일 시스템에 저장
        let photoEntities = try await diary.photos.asyncMap { photo in
            let fileName = try await fileStorageManager.savePhoto(photo.imageData)
            return PhotoEntity(
                id: photo.id,
                fileName: fileName,
                caption: photo.caption,
                order: photo.order
            )
        }

        // 2. SwiftData에 메타데이터 저장
        let entity = DiaryEntity(
            id: diary.id,
            date: diary.date,
            content: diary.content,
            photos: photoEntities
        )
        try await swiftDataManager.save(entity)
    }
}
```

### 4. 로컬 사진 저장소

#### FileStorageManager
```swift
final class FileStorageManager {
    private let fileManager = FileManager.default
    private let photosDirectory: URL

    init() {
        let documentsPath = fileManager.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
        self.photosDirectory = documentsPath.appendingPathComponent("Photos")
        createPhotosDirectoryIfNeeded()
    }

    func savePhoto(_ data: Data?) async throws -> String {
        guard let data = data else { throw StorageError.invalidData }
        let fileName = "\(UUID().uuidString).jpg"
        let fileURL = photosDirectory.appendingPathComponent(fileName)
        try data.write(to: fileURL)
        return fileName
    }

    func loadPhoto(_ fileName: String) async throws -> Data {
        let fileURL = photosDirectory.appendingPathComponent(fileName)
        return try Data(contentsOf: fileURL)
    }

    func deletePhoto(_ fileName: String) async throws {
        let fileURL = photosDirectory.appendingPathComponent(fileName)
        try fileManager.removeItem(at: fileURL)
    }
}
```

### 5. Mock 인증

#### LoginFeature
```swift
struct LoginFeature: Reducer {
    struct State: Equatable {
        var isLoading: Bool = false
    }

    enum Action: Equatable {
        case loginButtonTapped
        case loginCompleted
    }

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .loginButtonTapped:
                state.isLoading = true
                // Mock delay
                return .run { send in
                    try await Task.sleep(for: .seconds(0.5))
                    await send(.loginCompleted)
                }

            case .loginCompleted:
                state.isLoading = false
                return .none
            }
        }
    }
}
```

---

## 구현 순서 (단계별)

### Step 1: 프로젝트 기반 설정
1. Tuist 설치: `curl -Ls https://install.tuist.io | bash`
2. `Project.swift` 작성 (Tuist manifest)
3. `Workspace.swift` 작성
4. `tuist generate` 실행하여 Xcode 프로젝트 생성
5. TCA 의존성 추가 (SPM)

### Step 2: Domain Layer 구현
1. Domain entities 작성 (`Diary.swift`, `Photo.swift`, `User.swift`)
2. Repository protocols 작성
3. Use cases 작성

### Step 3: Data Layer 구현
1. SwiftData models 작성 (`DiaryEntity.swift`, `PhotoEntity.swift`)
2. `SwiftDataManager.swift` 구현
3. `FileStorageManager.swift` 구현
4. `DiaryRepository.swift` 구현
5. `MockAuthDataSource.swift` 구현

### Step 4: Theme & Common UI
1. `ALDColors.swift` - 컬러 팔레트 정의
2. `ALDFonts.swift` - 타이포그래피 정의
3. `ALDSpacing.swift` - 간격 상수 정의
4. 공통 컴포넌트 작성 (`ALDButton`, `ALDTextField`, `PhotoCaptionCard`)
5. Extension 작성 (`View+Extensions`, `Date+Extensions`)

### Step 5: TCA Features - Authentication
1. `LoginFeature.swift` 작성 (Mock 인증 로직)
2. `LoginView.swift` 작성 (간단한 로그인 UI)
3. `AuthRepository.swift` 작성 (Mock 구현)

### Step 6: TCA Features - Root & Navigation
1. `RootFeature.swift` 작성 (네비게이션 코디네이터)
2. `RootView.swift` 작성 (NavigationStack)
3. 인증 상태 관리 구현

### Step 7: TCA Features - Diary List
1. `DiaryListFeature.swift` 작성
2. `DiaryListView.swift` 작성
3. `DiaryRowView.swift` 작성
4. DiaryRepository 연동

### Step 8: TCA Features - Diary Detail
1. `DiaryDetailFeature.swift` 작성
2. `DiaryDetailView.swift` 작성
3. 컴포넌트 작성 (`DiaryHeaderView`, `DiaryContentView`, `PhotoGalleryView`)
4. Edit 버튼 → Editor 화면 네비게이션 구현

### Step 9: TCA Features - Diary Editor
1. `DiaryEditorFeature.swift` 작성 (생성/수정 로직)
2. `DiaryEditorView.swift` 작성
3. PhotosPicker 통합
4. 사진 캡션 편집 구현
5. Save 기능 구현

### Step 10: 통합 & 테스트
1. RootFeature에 모든 TCA features 연결
2. 전체 사용자 플로우 테스트
   - 로그인 → 리스트 → 작성 → 저장
   - 로그인 → 리스트 → 보기 → 수정 → 저장
   - 로그인 → 리스트 → 삭제
3. 버그 수정 및 엣지 케이스 처리

### Step 11: UI 개선
1. 로딩 상태 추가
2. 빈 상태 UI 추가
3. 에러 핸들링 및 Alert 추가
4. 애니메이션 및 전환 효과 개선

### Step 12: 최종 검증
1. 실제 디바이스에서 테스트
2. 메모리 관리 확인 (사진 로딩)
3. SwiftData 영속성 확인
4. 파일 시스템 정리 로직 확인

---

## 데이터 플로우

### 일기 작성 플로우
```
User Action (DiaryEditorView)
    ↓
TCA Action (.saveTapped) → DiaryEditorFeature
    ↓
Reducer Logic (validate, prepare data)
    ↓
Effect (async operation)
    ↓
Use Case (DiaryUseCases.createDiary)
    ↓
Repository (DiaryRepository.saveDiary)
    ↓
    ├─→ FileStorageManager.savePhoto (사진을 파일로 저장)
    └─→ SwiftDataManager.save (메타데이터 저장)
    ↓
Success/Failure Result
    ↓
TCA Action (.diarySaved or .error)
    ↓
State Update
    ↓
View Re-render
```

---

## iOS 권한 설정

### Info.plist 필수 항목

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>일기에 첨부할 사진을 선택하기 위해 사진 라이브러리 접근 권한이 필요합니다.</string>

<key>NSPhotoLibraryAddUsageDescription</key>
<string>사진을 저장하기 위해 사진 라이브러리 접근 권한이 필요합니다.</string>
```

---

## 주요 기술적 결정 사항

### 1. Clean Architecture를 선택한 이유
- **관심사 분리**: Domain 로직이 프레임워크에 독립적
- **테스트 용이성**: 각 레이어를 독립적으로 테스트 가능
- **유연성**: 구현을 쉽게 교체 가능 (예: SwiftData → Core Data)
- **유지보수성**: 명확한 경계와 책임

### 2. TCA를 선택한 이유
- **예측 가능한 상태 관리**: 단일 진실 공급원 (Single Source of Truth)
- **테스트 가능**: 순수 함수, Reducer를 쉽게 테스트
- **조합 가능**: Feature를 중첩하고 재사용 가능
- **Side Effects**: 비동기 작업을 구조화된 방식으로 처리
- **네비게이션**: NavigationStack에 대한 내장 지원

### 3. SwiftData를 선택한 이유
- **최신 API**: Swift-first, 타입 안전
- **SwiftUI 통합**: SwiftUI views와 자연스러운 통합
- **관계 관리**: 관계를 자동으로 처리
- **마이그레이션**: Core Data보다 쉬운 마이그레이션

### 4. 사진을 로컬 파일 시스템에 저장하는 이유
- **성능**: 데이터베이스에 큰 blob을 저장하지 않음
- **유연성**: 백업, 내보내기, 마이그레이션이 쉬움
- **SwiftData 권장사항**: 참조를 저장하고 데이터는 저장하지 않음

### 5. Repository Pattern을 사용하는 이유
- **추상화**: Domain이 데이터 소스에 의존하지 않음
- **테스트 가능성**: 테스트를 위해 쉽게 Mock 가능
- **단일 책임**: Repository가 데이터 접근 로직을 처리

---

## 잠재적 과제 및 해결 방안

### 과제 1: TCA 학습 곡선
**해결 방안**:
- 간단한 feature부터 시작 (Login, List)
- TCA 예제 및 문서 참고
- TestStore를 사용하여 학습 및 디버깅

### 과제 2: SwiftData 관계 처리
**해결 방안**:
- `@Relationship(deleteRule: .cascade)` 사용하여 자동 정리
- 초기에 관계 동작 테스트
- Xcode의 SwiftData 프리뷰 사용

### 과제 3: 사진 메모리 관리
**해결 방안**:
- 필요할 때만 사진을 lazy loading
- 리스트에서 썸네일 이미지 사용
- 이미지 압축 구현
- 메모리 경고 발생 시 캐시 정리

### 과제 4: 파일 시스템 정리
**해결 방안**:
- 일기 삭제 시 사진 파일도 삭제
- 앱 실행 시 고아 파일 정리 구현
- 파일 크기 제한 및 사용자 경고 추가

---

## Phase 2 미리보기 (추후 구현)

Phase 2에서는 다음 기능들이 추가될 예정입니다:

### 주요 추가 사항
1. **캘린더 뷰**: FSCalendar 또는 커스텀 SwiftUI 캘린더
2. **EventKit**: iOS 기본 캘린더 이벤트 읽기
3. **CoreLocation**: 실제 위치 정보 가져오기
4. **WeatherKit**: 날씨 정보 가져오기
5. **향상된 DiaryDetailView**: 위치 + 날씨 + 이벤트 헤더

### 새로운 모델
```swift
struct CalendarEvent: Identifiable {
    let id: String
    let title: String
    let startDate: Date
    let endDate: Date
}

struct Location: Equatable {
    let latitude: Double
    let longitude: Double
    let placeName: String?
}

struct Weather: Equatable {
    let condition: String
    let temperature: Double
    let icon: String
}
```

### 추가 권한
- **EventKit**: `NSCalendarsUsageDescription`
- **Location**: `NSLocationWhenInUseUsageDescription`
- **WeatherKit**: Xcode에서 capability 활성화

---

## 핵심 파일 목록

구현 시 가장 중요한 파일들:

1. **Project.swift** - Tuist 프로젝트 정의 (프로젝트 구조의 기초)
2. **RootFeature.swift** - 앱 레벨 네비게이션 코디네이터
3. **DiaryEntity.swift** - SwiftData 영속성 스키마
4. **DiaryRepository.swift** - 핵심 데이터 접근 레이어
5. **DiaryEditorFeature.swift** - 가장 복잡한 사용자 인터랙션 플로우

---

## 요약

이 플랜은 AllDayary Phase 1을 기능적인 MVP로 구현하기 위한 완전한 로드맵을 제공합니다.

### Phase 1 구현 목표
- ✅ Mock 인증
- ✅ 일기 CRUD 작업
- ✅ 개별 캡션이 있는 로컬 사진 저장
- ✅ SwiftData 영속성
- ✅ TCA 상태 관리
- ✅ Clean, 유지보수 가능한 코드베이스

### 아키텍처 특징
- **Clean**: Clean Architecture로 관심사 분리
- **Scalable**: Phase 2 기능을 쉽게 추가 가능
- **Testable**: 각 레이어를 독립적으로 테스트 가능
- **Maintainable**: 명확한 구조와 네이밍 규칙
- **Modern**: SwiftUI, SwiftData, TCA, Tuist 사용

이 플랜을 따라 구현하면 Phase 2 (캘린더 뷰, iOS 시스템 통합, 향상된 UI)를 위한 견고한 기반이 마련됩니다.
