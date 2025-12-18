import Foundation
import SwiftData

/// 일기 저장소 구현
/// Domain의 DiaryRepositoryProtocol을 구현하여 SwiftData와 FileStorage를 사용
final class DiaryRepository: DiaryRepositoryProtocol {
    private let swiftDataManager: SwiftDataManager
    private let fileStorageManager: FileStorageManager

    init(
        swiftDataManager: SwiftDataManager,
        fileStorageManager: FileStorageManager
    ) {
        self.swiftDataManager = swiftDataManager
        self.fileStorageManager = fileStorageManager
    }

    // MARK: - Fetch Operations

    /// 모든 일기 목록 조회
    func fetchAllDiaries() async throws -> [Diary] {
        let entities = try await MainActor.run {
            try swiftDataManager.fetchDiaries()
        }

        return try await entities.asyncMap { entity in
            try await entity.toDomain(photoStorage: fileStorageManager)
        }
    }

    /// 특정 일기 조회
    func fetchDiary(id: UUID) async throws -> Diary? {
        guard let entity = try await MainActor.run(body: {
            try swiftDataManager.fetchDiary(id: id)
        }) else {
            return nil
        }

        return try await entity.toDomain(photoStorage: fileStorageManager)
    }

    /// 특정 날짜의 일기 목록 조회
    func fetchDiaries(on date: Date) async throws -> [Diary] {
        let entities = try await MainActor.run {
            try swiftDataManager.fetchDiaries(on: date)
        }

        return try await entities.asyncMap { entity in
            try await entity.toDomain(photoStorage: fileStorageManager)
        }
    }

    /// 날짜 범위로 일기 목록 조회
    func fetchDiaries(from startDate: Date, to endDate: Date) async throws -> [Diary] {
        let entities = try await MainActor.run {
            try swiftDataManager.fetchDiaries(from: startDate, to: endDate)
        }

        return try await entities.asyncMap { entity in
            try await entity.toDomain(photoStorage: fileStorageManager)
        }
    }

    // MARK: - Save Operation

    /// 일기 저장 (생성 또는 업데이트)
    func saveDiary(_ diary: Diary) async throws {
        // 1. 사진을 파일 시스템에 저장하고 PhotoEntity 생성
        let photoEntities = try await diary.photos.asyncMap { photo -> PhotoEntity in
            guard let imageData = photo.imageData, !imageData.isEmpty else {
                throw RepositoryError.invalidPhotoData
            }

            // 파일 저장
            let fileName = try await fileStorageManager.savePhoto(imageData)

            // PhotoEntity 생성
            return PhotoEntity.fromDomain(photo, fileName: fileName)
        }

        // 2. DiaryEntity 생성
        let diaryEntity = DiaryEntity.fromDomain(diary, photoEntities: photoEntities)

        // 3. 기존 일기가 있는 경우 이전 사진 파일 삭제
        let existingDiary = try await MainActor.run {
            try swiftDataManager.fetchDiary(id: diary.id)
        }

        if let existingDiary = existingDiary {
            for photoEntity in existingDiary.photos {
                try? await fileStorageManager.deletePhoto(photoEntity.fileName)
            }
        }

        // 4. SwiftData에 저장
        try await MainActor.run {
            try swiftDataManager.saveDiary(diaryEntity)
        }
    }

    // MARK: - Delete Operation

    /// 일기 삭제
    func deleteDiary(id: UUID) async throws {
        // 1. 일기 조회
        guard let entity = try await MainActor.run(body: {
            try swiftDataManager.fetchDiary(id: id)
        }) else {
            throw RepositoryError.diaryNotFound
        }

        // 2. 연관된 사진 파일 삭제
        for photoEntity in entity.photos {
            try await fileStorageManager.deletePhoto(photoEntity.fileName)
        }

        // 3. SwiftData에서 일기 삭제
        try await MainActor.run {
            try swiftDataManager.deleteDiary(entity)
        }
    }

    // MARK: - Cleanup

    /// 고아 파일 정리
    /// SwiftData에 없는 사진 파일을 삭제
    func cleanupOrphanFiles() async throws {
        // 1. 모든 일기의 사진 파일명 수집
        let allDiaries = try await MainActor.run {
            try swiftDataManager.fetchDiaries()
        }

        var validFileNames = Set<String>()
        for diary in allDiaries {
            for photo in diary.photos {
                validFileNames.insert(photo.fileName)
            }
        }

        // 2. 파일 시스템에서 고아 파일 삭제
        try await fileStorageManager.cleanupOrphanFiles(validFileNames: validFileNames)

        // 3. SwiftData에서 고아 PhotoEntity 정리
        try await MainActor.run {
            try swiftDataManager.cleanupOrphanPhotos()
        }
    }
}

// MARK: - Error

enum RepositoryError: Error, LocalizedError {
    case diaryNotFound
    case invalidPhotoData
    case saveFailed
    case deleteFailed

    var errorDescription: String? {
        switch self {
        case .diaryNotFound:
            return "일기를 찾을 수 없습니다."
        case .invalidPhotoData:
            return "유효하지 않은 사진 데이터입니다."
        case .saveFailed:
            return "일기 저장에 실패했습니다."
        case .deleteFailed:
            return "일기 삭제에 실패했습니다."
        }
    }
}
