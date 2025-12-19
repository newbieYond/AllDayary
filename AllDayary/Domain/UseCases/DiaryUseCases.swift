import Foundation

/// 일기 관련 비즈니스 로직을 담당하는 Use Case
struct DiaryUseCases {
    private let diaryRepository: any DiaryRepositoryProtocol
    private let photoStorage: any PhotoStorageProtocol

    init(
        diaryRepository: any DiaryRepositoryProtocol,
        photoStorage: any PhotoStorageProtocol
    ) {
        self.diaryRepository = diaryRepository
        self.photoStorage = photoStorage
    }

    // MARK: - 조회

    /// 모든 일기 목록 조회
    func fetchAllDiaries() async throws -> [Diary] {
        try await diaryRepository.fetchAllDiaries()
    }

    /// 특정 일기 조회
    func fetchDiary(id: UUID) async throws -> Diary? {
        try await diaryRepository.fetchDiary(id: id)
    }

    /// 특정 날짜의 일기 목록 조회
    func fetchDiaries(on date: Date) async throws -> [Diary] {
        try await diaryRepository.fetchDiaries(on: date)
    }

    /// 날짜 범위로 일기 목록 조회
    func fetchDiaries(from startDate: Date, to endDate: Date) async throws -> [Diary] {
        try await diaryRepository.fetchDiaries(from: startDate, to: endDate)
    }

    // MARK: - 생성

    /// 새로운 일기 생성
    func createDiary(
        date: Date,
        content: String,
        photos: [Photo]
    ) async throws -> Diary {
        // 유효성 검사
        guard !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw DiaryError.emptyContent
        }

        // 일기 생성
        let diary = Diary(
            date: date,
            content: content,
            photos: photos
        )

        // 저장
        try await diaryRepository.saveDiary(diary)

        return diary
    }

    // MARK: - 수정

    /// 기존 일기 수정
    func updateDiary(
        _ diary: Diary,
        date: Date? = nil,
        content: String? = nil,
        photos: [Photo]? = nil
    ) async throws -> Diary {
        // 내용이 수정된 경우 유효성 검사
        if let newContent = content {
            guard !newContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw DiaryError.emptyContent
            }
        }

        // 업데이트된 일기 생성
        let updatedDiary = diary.updated(
            date: date,
            content: content,
            photos: photos
        )

        // 저장
        try await diaryRepository.saveDiary(updatedDiary)

        return updatedDiary
    }

    // MARK: - 삭제

    /// 일기 삭제
    func deleteDiary(_ diary: Diary) async throws {
        // 연관된 사진 파일도 삭제
        for photo in diary.photos {
            // 파일명이 있는 경우에만 삭제 시도
            if let imageData = photo.imageData, !imageData.isEmpty {
                // 실제로는 fileName을 저장해야 하지만,
                // 현재는 Photo 모델에 fileName 정보가 없으므로
                // Repository에서 처리하도록 함
            }
        }

        // 일기 삭제
        try await diaryRepository.deleteDiary(id: diary.id)
    }

    /// ID로 일기 삭제
    func deleteDiary(id: UUID) async throws {
        // 일기 조회
        guard let diary = try await diaryRepository.fetchDiary(id: id) else {
            throw DiaryError.diaryNotFound
        }

        // 일기 삭제
        try await deleteDiary(diary)
    }

    // MARK: - 검색

    /// 내용으로 일기 검색
    func searchDiaries(query: String) async throws -> [Diary] {
        let allDiaries = try await diaryRepository.fetchAllDiaries()
        let lowercasedQuery = query.lowercased()

        return allDiaries.filter { diary in
            diary.content.lowercased().contains(lowercasedQuery)
        }
    }

    /// 특정 월의 일기 개수 조회
    func getDiaryCount(for month: Date) async throws -> Int {
        let calendar = Calendar.current
        guard let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: month)),
              let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth) else {
            return 0
        }

        let diaries = try await diaryRepository.fetchDiaries(from: startOfMonth, to: endOfMonth)
        return diaries.count
    }
}

// MARK: - Error

enum DiaryError: Error, LocalizedError {
    case emptyContent
    case diaryNotFound
    case invalidDate
    case photoLoadFailed

    var errorDescription: String? {
        switch self {
        case .emptyContent:
            return "일기 내용을 입력해주세요."
        case .diaryNotFound:
            return "일기를 찾을 수 없습니다."
        case .invalidDate:
            return "올바른 날짜를 선택해주세요."
        case .photoLoadFailed:
            return "사진을 불러오는데 실패했습니다."
        }
    }
}
