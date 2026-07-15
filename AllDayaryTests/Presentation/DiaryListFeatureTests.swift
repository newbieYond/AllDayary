import XCTest
@testable import AllDayary

@MainActor
final class DiaryListFeatureTests: XCTestCase {
    func test일기를선택하면수정화면으로이동한다() {
        let diary = Diary(date: .now, content: "기존 일기")
        let feature = DiaryListFeature(diaryRepository: MockDiaryRepository())

        feature.editDiary(diary)

        guard case let .editor(editor) = feature.destination else {
            return XCTFail("일기 수정 화면이 열려야 합니다.")
        }
        XCTAssertEqual(editor.mode.diary?.id, diary.id)
    }

    func test캘린더일정추가를선택하면작성화면으로이동한다() {
        let feature = DiaryListFeature(diaryRepository: MockDiaryRepository())

        feature.createCalendarEvent()

        guard case .calendarEventEditor = feature.destination else {
            return XCTFail("캘린더 일정 작성 화면이 열려야 합니다.")
        }
    }
}
