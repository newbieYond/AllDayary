import Foundation

/// 일기 저장소 프로토콜
/// Data Layer에서 구현되며 Domain Layer에서는 이 프로토콜만 의존
protocol DiaryRepositoryProtocol: Sendable {
    /// 모든 일기 목록 조회
    /// - Returns: 날짜순으로 정렬된 일기 목록 (최신순)
    func fetchAllDiaries() async throws -> [Diary]

    /// 특정 일기 조회
    /// - Parameter id: 일기 고유 ID
    /// - Returns: 일기 또는 nil
    func fetchDiary(id: UUID) async throws -> Diary?

    /// 일기 저장 (생성 또는 업데이트)
    /// - Parameter diary: 저장할 일기
    func saveDiary(_ diary: Diary) async throws

    /// 일기 삭제
    /// - Parameter id: 삭제할 일기의 고유 ID
    func deleteDiary(id: UUID) async throws

    /// 특정 날짜의 일기 목록 조회
    /// - Parameter date: 조회할 날짜
    /// - Returns: 해당 날짜의 일기 목록
    func fetchDiaries(on date: Date) async throws -> [Diary]

    /// 날짜 범위로 일기 목록 조회
    /// - Parameters:
    ///   - startDate: 시작 날짜
    ///   - endDate: 종료 날짜
    /// - Returns: 날짜 범위 내의 일기 목록
    func fetchDiaries(from startDate: Date, to endDate: Date) async throws -> [Diary]
}
