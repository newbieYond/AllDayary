import Foundation
import SwiftData

/// SwiftData 관리자
/// ModelContext를 사용하여 데이터베이스 CRUD 작업 수행
@MainActor
final class SwiftDataManager {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Diary Operations

    /// 모든 일기 조회 (최신순 정렬)
    func fetchDiaries() throws -> [DiaryEntity] {
        let descriptor = FetchDescriptor<DiaryEntity>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    /// 특정 일기 조회
    func fetchDiary(id: UUID) throws -> DiaryEntity? {
        let descriptor = FetchDescriptor<DiaryEntity>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }

    /// 특정 날짜의 일기 목록 조회
    func fetchDiaries(on date: Date) throws -> [DiaryEntity] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else {
            return []
        }

        let descriptor = FetchDescriptor<DiaryEntity>(
            predicate: #Predicate { diary in
                diary.date >= startOfDay && diary.date < endOfDay
            },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    /// 날짜 범위로 일기 목록 조회
    func fetchDiaries(from startDate: Date, to endDate: Date) throws -> [DiaryEntity] {
        let descriptor = FetchDescriptor<DiaryEntity>(
            predicate: #Predicate { diary in
                diary.date >= startDate && diary.date <= endDate
            },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    /// 일기 저장 (생성 또는 업데이트)
    func saveDiary(_ diary: DiaryEntity) throws {
        // 기존 일기인 경우 업데이트
        if let existingDiary = try fetchDiary(id: diary.id) {
            existingDiary.date = diary.date
            existingDiary.title = diary.title
            existingDiary.content = diary.content
            existingDiary.mood = diary.mood
            existingDiary.updatedAt = Date()

            // 기존 사진 삭제
            existingDiary.photos.forEach { modelContext.delete($0) }

            // 새 사진 추가
            existingDiary.photos = diary.photos
        } else {
            // 새 일기 추가
            modelContext.insert(diary)
        }

        try modelContext.save()
    }

    /// 일기 삭제
    func deleteDiary(id: UUID) throws {
        guard let diary = try fetchDiary(id: id) else {
            throw SwiftDataError.diaryNotFound
        }

        modelContext.delete(diary)
        try modelContext.save()
    }

    /// 일기 삭제 (엔티티로)
    func deleteDiary(_ diary: DiaryEntity) throws {
        modelContext.delete(diary)
        try modelContext.save()
    }

    // MARK: - Photo Operations

    /// 특정 사진 조회
    func fetchPhoto(id: UUID) throws -> PhotoEntity? {
        let descriptor = FetchDescriptor<PhotoEntity>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }

    /// 고아 사진 조회 (일기와 연결되지 않은 사진)
    func fetchOrphanPhotos() throws -> [PhotoEntity] {
        let descriptor = FetchDescriptor<PhotoEntity>(
            predicate: #Predicate { $0.diary == nil }
        )
        return try modelContext.fetch(descriptor)
    }

    /// 고아 사진 정리
    func cleanupOrphanPhotos() throws {
        let orphanPhotos = try fetchOrphanPhotos()
        orphanPhotos.forEach { modelContext.delete($0) }
        try modelContext.save()
    }

    // MARK: - Statistics

    /// 전체 일기 개수
    func getTotalDiaryCount() throws -> Int {
        let descriptor = FetchDescriptor<DiaryEntity>()
        return try modelContext.fetchCount(descriptor)
    }

    /// 특정 월의 일기 개수
    func getDiaryCount(for month: Date) throws -> Int {
        let calendar = Calendar.current
        guard let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: month)),
              let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth) else {
            return 0
        }

        let descriptor = FetchDescriptor<DiaryEntity>(
            predicate: #Predicate { diary in
                diary.date >= startOfMonth && diary.date <= endOfMonth
            }
        )
        return try modelContext.fetchCount(descriptor)
    }
}

// MARK: - Error

enum SwiftDataError: Error, LocalizedError {
    case diaryNotFound
    case photoNotFound
    case saveFailed
    case deleteFailed
    case fetchFailed

    var errorDescription: String? {
        switch self {
        case .diaryNotFound:
            return "일기를 찾을 수 없습니다."
        case .photoNotFound:
            return "사진을 찾을 수 없습니다."
        case .saveFailed:
            return "저장에 실패했습니다."
        case .deleteFailed:
            return "삭제에 실패했습니다."
        case .fetchFailed:
            return "데이터를 불러오는데 실패했습니다."
        }
    }
}
