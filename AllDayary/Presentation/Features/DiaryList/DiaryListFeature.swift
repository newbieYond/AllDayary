import Foundation
import Observation

/// 일기 목록의 조회와 화면 전환을 관리합니다.
@MainActor
@Observable
final class DiaryListFeature {
    enum Destination: Identifiable {
        case detail(DiaryDetailFeature)
        case editor(DiaryEditorFeature)

        var id: UUID {
            switch self {
            case let .detail(feature): feature.id
            case let .editor(feature): feature.id
            }
        }
    }

    var diaries: [Diary] = []
    var isLoading = false
    var error: String?
    var destination: Destination?

    private let diaryRepository: any DiaryRepositoryProtocol

    init(diaryRepository: any DiaryRepositoryProtocol) {
        self.diaryRepository = diaryRepository
    }

    func loadDiaries() {
        guard !isLoading else { return }
        isLoading = true
        error = nil

        Task { [weak self] in
            do {
                let diaries = try await self?.diaryRepository.fetchAllDiaries() ?? []
                self?.diaries = diaries
                self?.isLoading = false
            } catch {
                self?.isLoading = false
                self?.error = error.localizedDescription
            }
        }
    }

    func createDiary() {
        destination = .editor(makeEditor(mode: .create))
    }

    func showDiary(_ diary: Diary) {
        destination = .detail(DiaryDetailFeature(
            diary: diary,
            diaryRepository: diaryRepository,
            onUpdated: { [weak self] diary in
                self?.replace(diary)
                self?.destination = nil
            },
            onDismiss: { [weak self] in
                self?.destination = nil
            }
        ))
    }

    func deleteDiary(id: UUID) {
        Task { [weak self] in
            do {
                try await self?.diaryRepository.deleteDiary(id: id)
                self?.diaries.removeAll { $0.id == id }
            } catch {
                self?.error = error.localizedDescription
            }
        }
    }

    private func makeEditor(mode: DiaryEditorFeature.EditMode) -> DiaryEditorFeature {
        DiaryEditorFeature(
            mode: mode,
            diaryRepository: diaryRepository,
            onSaved: { [weak self] diary in
                self?.replace(diary)
                self?.destination = nil
            },
            onCancelled: { [weak self] in
                self?.destination = nil
            }
        )
    }

    private func replace(_ diary: Diary) {
        if let index = diaries.firstIndex(where: { $0.id == diary.id }) {
            diaries[index] = diary
        } else {
            diaries.append(diary)
        }
        diaries.sort { $0.date > $1.date }
    }
}

/// 미리보기와 테스트에서 사용하는 메모리 기반 저장소입니다.
final class MockDiaryRepository: @unchecked Sendable, DiaryRepositoryProtocol {
    func fetchAllDiaries() async throws -> [Diary] { [] }
    func fetchDiary(id: UUID) async throws -> Diary? { nil }
    func saveDiary(_ diary: Diary) async throws {}
    func deleteDiary(id: UUID) async throws {}
    func fetchDiaries(on date: Date) async throws -> [Diary] { [] }
    func fetchDiaries(from startDate: Date, to endDate: Date) async throws -> [Diary] { [] }
}
