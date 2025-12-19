import Foundation
import Observation

/// 일기 상세 화면과 수정 화면 전환을 관리합니다.
@MainActor
@Observable
final class DiaryDetailFeature: Identifiable {
    let id = UUID()
    var diary: Diary
    var editor: DiaryEditorFeature?
    var error: String?

    private let diaryRepository: any DiaryRepositoryProtocol
    private let onUpdated: @MainActor (Diary) -> Void
    private let onDismiss: @MainActor () -> Void

    init(
        diary: Diary,
        diaryRepository: any DiaryRepositoryProtocol,
        onUpdated: @escaping @MainActor (Diary) -> Void,
        onDismiss: @escaping @MainActor () -> Void
    ) {
        self.diary = diary
        self.diaryRepository = diaryRepository
        self.onUpdated = onUpdated
        self.onDismiss = onDismiss
    }

    func editDiary() {
        editor = DiaryEditorFeature(
            mode: .edit(diary),
            diaryRepository: diaryRepository,
            onSaved: { [weak self] diary in
                self?.diary = diary
                self?.editor = nil
                self?.onUpdated(diary)
            },
            onCancelled: { [weak self] in
                self?.editor = nil
            }
        )
    }

    func dismiss() {
        onDismiss()
    }
}
