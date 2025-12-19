# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

AllDayary is a diary iOS app built with SwiftUI and Observation. Currently in Phase 1, it's a local-only MVP without server integration.

**Key Technologies:**
- Swift + SwiftUI
- SwiftUI Observation (`@Observable`) for state management
- SwiftData for local persistence
- Tuist for project generation
- Clean Architecture (Domain, Data, Presentation layers)

**Naming Convention:** Use `ALD` prefix (AllDayary abbreviation) for all custom components.

## Build & Development Commands

### Tuist Commands
```bash
# Install dependencies
tuist install

# Generate Xcode project (required after any Tuist config changes)
tuist generate

# Build the app
tuist build AllDayary

# Run the app
tuist run AllDayary

# Clean generated files
tuist clean
```

### Version Management
```bash
# Current Tuist version is managed by mise.toml (4.116.2)
# To use a different version:
mise install tuist@<version>
mise use tuist@<version>
```

### Xcode Commands
```bash
# Open workspace (always use .xcworkspace, not .xcodeproj)
open AllDayary.xcworkspace
```

## Architecture

### Clean Architecture Layers

**Domain Layer** (`AllDayary/Domain/`)
- Pure Swift, no framework dependencies
- Contains:
  - **Entities**: Business models (Diary, Photo, User)
  - **UseCases**: Business logic (DiaryUseCases, AuthUseCases)
  - **RepositoryInterfaces**: Abstract protocols for data access

**Data Layer** (`AllDayary/Data/`)
- Implements Domain protocols
- Contains:
  - **Models**: SwiftData entities (DiaryEntity, PhotoEntity) - database models
  - **DataSources/Local**: SwiftDataManager, FileStorageManager
  - **DataSources/Mock**: MockAuthDataSource (for Phase 1 testing)
  - **Repositories**: DiaryRepository, AuthRepository (implement Domain protocols)

**Presentation Layer** (`AllDayary/Presentation/`)
- SwiftUI + Observation
- Contains:
  - **Features**: `@Observable` state objects and SwiftUI views (each has Feature.swift + View.swift)
    - Root: App-level navigation coordinator
    - Auth: Login (mock authentication)
    - DiaryList, DiaryDetail, DiaryEditor (TODO: Step 7-9)
  - **Common/Views**: Reusable UI components (ALDButton, ALDTextField, etc.)
  - **Theme**: Design system (ALDColors, ALDFonts, ALDSpacing, ALDIcons)

### Key Architecture Patterns

**Data Flow:**
```
User Action → Feature Method → async Use Case/Repository → SwiftData/FileStorage
                              ↓
                        @Observable State Update → View Re-render
```

**Photo Storage Strategy:**
- Metadata (caption, order) stored in SwiftData
- Actual image files stored in Documents/Photos/ directory
- Photos are compressed to max 2048px and JPEG quality 0.8

**Dependency Injection:**
- Inject repository protocols through feature initializers.
- Example: `DiaryListFeature(diaryRepository: diaryRepository)`

### Important Concurrency Rules

**SwiftData is @MainActor-bound:**
```swift
// ✅ CORRECT: Separate MainActor.run blocks
let entity = try await MainActor.run {
    try swiftDataManager.fetchDiary(id: id)
}
// Do async work outside MainActor
try await fileStorageManager.deletePhoto(fileName)

try await MainActor.run {
    try swiftDataManager.save(entity)
}

// ❌ WRONG: Cannot call async inside MainActor.run
try await MainActor.run {
    try await fileStorageManager.deletePhoto(fileName) // ERROR!
}
```

## Phase Implementation Status

**Phase 1 (Current - Local MVP):**
- ✅ Step 1-6: Project setup, Domain, Data, Theme, Auth, Root navigation
- ⏳ Step 7-9: DiaryList, DiaryDetail, DiaryEditor features (TODO)

**Phase 2+ (Future):**
- Calendar view with monthly grid
- EventKit integration (iOS Calendar events)
- CoreLocation (location tracking)
- WeatherKit (weather data)
- Firebase integration (Auth, Functions, Storage)

## Theme System

Design tokens are centralized in `Presentation/Theme/`:
- **ALDColors**: Color palette with semantic names
- **ALDFonts**: Typography scale
- **ALDSpacing**: 8pt grid system
- **ALDIcons**: SF Symbols icon name constants

## Testing

Currently no tests implemented. When adding tests:
- Unit tests go in `AllDayaryTests/`
- UI tests go in `AllDayaryUITests/`
- Test `@Observable` feature state and repository interactions with XCTest

## Important Files

- `Tuist.swift`: Tuist configuration (at project root)
- `Project.swift`: Tuist project manifest
- `AllDayaryApp.swift`: App entry point with SwiftData container setup
- `RootFeature.swift`: Top-level navigation and authentication coordinator

## Common Issues

**Build Error: "None of the input catalogs contained AppIcon"**
- Ensure `AllDayary/Resources/Assets.xcassets/AppIcon.appiconset/Contents.json` exists

**Concurrency Error in Repository:**
- Never call async functions inside `MainActor.run { }` blocks
- Split into separate MainActor calls (see Concurrency Rules above)

**Tuist generate fails:**
- Check `mise.toml` has correct Tuist version
- Run `tuist clean` and regenerate
