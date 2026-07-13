import XCTest
@testable import AllDayary

@MainActor
final class DiaryEditorFeatureTests: XCTestCase {
    func test사진캡션을수정하면해당사진에반영된다() {
        let photo = Photo(caption: "수정 전", order: 0)
        let feature = makeFeature(photos: [photo])

        feature.updatePhotoCaption(id: photo.id, caption: "수정 후")

        XCTAssertEqual(feature.photos.first?.caption, "수정 후")
    }

    func test사진을삭제하면목록에서제거된다() {
        let firstPhoto = Photo(caption: "첫 번째", order: 0)
        let secondPhoto = Photo(caption: "두 번째", order: 1)
        let feature = makeFeature(photos: [firstPhoto, secondPhoto])

        feature.deletePhoto(id: firstPhoto.id)

        XCTAssertEqual(feature.photos, [secondPhoto])
    }

    func test내용이비어있으면저장할수없다() {
        let feature = DiaryEditorFeature(
            mode: .create,
            diaryRepository: PreviewDiaryRepository(),
            onSaved: { _ in },
            onCancelled: {}
        )

        XCTAssertFalse(feature.canSave)
    }

    private func makeFeature(photos: [Photo]) -> DiaryEditorFeature {
        DiaryEditorFeature(
            mode: .edit(Diary(date: .now, content: "테스트 일기", photos: photos)),
            diaryRepository: PreviewDiaryRepository(),
            onSaved: { _ in },
            onCancelled: {}
        )
    }
}

private final class PreviewDiaryRepository: @unchecked Sendable, DiaryRepositoryProtocol {
    func fetchAllDiaries() async throws -> [Diary] { [] }
    func fetchDiary(id: UUID) async throws -> Diary? { nil }
    func saveDiary(_ diary: Diary) async throws {}
    func deleteDiary(id: UUID) async throws {}
    func fetchDiaries(on date: Date) async throws -> [Diary] { [] }
    func fetchDiaries(from startDate: Date, to endDate: Date) async throws -> [Diary] { [] }
}
