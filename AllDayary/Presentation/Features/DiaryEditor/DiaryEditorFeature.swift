import Foundation
import Observation

/// 일기 작성·수정 화면의 상태와 저장 동작을 관리합니다.
@MainActor
@Observable
final class DiaryEditorFeature: Identifiable {
    enum EditMode {
        case create
        case edit(Diary)

        var diary: Diary? {
            guard case let .edit(diary) = self else { return nil }
            return diary
        }
    }

    let id = UUID()
    let mode: EditMode
    var date: Date
    var title: String
    var content: String
    var mood: String?
    var photos: [Photo]
    var isLoading = false
    var isImportingPhotos = false
    var error: String?

    private let diaryRepository: any DiaryRepositoryProtocol
    private let onSaved: @MainActor (Diary) -> Void
    private let onCancelled: @MainActor () -> Void

    init(
        mode: EditMode,
        diaryRepository: any DiaryRepositoryProtocol,
        onSaved: @escaping @MainActor (Diary) -> Void,
        onCancelled: @escaping @MainActor () -> Void
    ) {
        self.mode = mode
        self.diaryRepository = diaryRepository
        self.onSaved = onSaved
        self.onCancelled = onCancelled

        switch mode {
        case .create:
            date = Date()
            title = ""
            content = ""
            mood = "🙂"
            photos = []
        case let .edit(diary):
            date = diary.date
            title = diary.title ?? diary.displayTitle
            content = diary.title == nil ? diary.displayContent : diary.content
            mood = diary.mood ?? "🙂"
            photos = diary.photos
        }
    }

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func save() {
        guard canSave, !isLoading else { return }
        isLoading = true
        error = nil

        let diary = Diary(
            id: mode.diary?.id ?? UUID(),
            date: date,
            title: title,
            content: content,
            mood: mood,
            photos: photos,
            createdAt: mode.diary?.createdAt ?? Date(),
            updatedAt: Date()
        )

        Task { [weak self] in
            do {
                try await self?.diaryRepository.saveDiary(diary)
                self?.isLoading = false
                self?.onSaved(diary)
            } catch {
                self?.isLoading = false
                self?.error = error.localizedDescription
            }
        }
    }

    func deletePhoto(id: Photo.ID) {
        photos.removeAll { $0.id == id }
    }

    func updatePhotoCaption(id: Photo.ID, caption: String) {
        guard let index = photos.firstIndex(where: { $0.id == id }) else { return }
        photos[index].caption = caption
    }

    /// 사진 선택을 시작합니다.
    func startPhotoImport() {
        guard !isImportingPhotos else { return }
        isImportingPhotos = true
    }

    /// 선택한 이미지 데이터를 일기 사진으로 추가합니다.
    func finishPhotoImport(imageDataItems: [Data], failedCount: Int) {
        defer { isImportingPhotos = false }

        for imageData in imageDataItems where !imageData.isEmpty {
            photos.append(Photo(
                imageData: imageData,
                order: photos.count
            ))
        }

        if failedCount > 0 {
            error = "선택한 사진 중 \(failedCount)장을 불러오지 못했습니다."
        }
    }

    func cancel() {
        onCancelled()
    }
}
