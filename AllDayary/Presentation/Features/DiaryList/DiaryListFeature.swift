import Foundation
import Observation

/// 일기 목록의 조회와 화면 전환을 관리합니다.
@MainActor
@Observable
final class DiaryListFeature {
    enum Destination: Identifiable {
        case editor(DiaryEditorFeature)
        case calendarEventEditor(CalendarEventEditorFeature)
        case calendarSettings(CalendarSettingsFeature)

        var id: UUID {
            switch self {
            case let .editor(feature): feature.id
            case let .calendarEventEditor(feature): feature.id
            case let .calendarSettings(feature): feature.id
            }
        }
    }

    var diaries: [Diary] = []
    var calendarEvents: [CalendarEvent] = []
    var isLoading = false
    var error: String?
    var destination: Destination?

    private let diaryRepository: any DiaryRepositoryProtocol
    private let calendarEventRepository: any CalendarEventRepositoryProtocol
    private let calendarSelectionStore: any CalendarSelectionStoreProtocol

    init(
        diaryRepository: any DiaryRepositoryProtocol,
        calendarEventRepository: any CalendarEventRepositoryProtocol = MockCalendarEventRepository(),
        calendarSelectionStore: any CalendarSelectionStoreProtocol = MockCalendarSelectionStore()
    ) {
        self.diaryRepository = diaryRepository
        self.calendarEventRepository = calendarEventRepository
        self.calendarSelectionStore = calendarSelectionStore
    }

    func loadDiaries() {
        guard !isLoading else { return }
        isLoading = true
        error = nil

        Task { [weak self] in
            do {
                let diaries = try await self?.diaryRepository.fetchAllDiaries() ?? []
                self?.diaries = diaries
                self?.calendarEvents = []
                guard self?.calendarSelectionStore.isCalendarVisible() != false else {
                    self?.calendarEvents = []
                    self?.isLoading = false
                    return
                }

                let futureCalendarDays = self?.calendarSelectionStore.futureCalendarDays() ?? 180
                let events = try await self?.calendarEventRepository.fetchEvents(
                    from: Calendar.current.date(byAdding: .month, value: -3, to: .now) ?? .now,
                    to: Calendar.current.date(byAdding: .day, value: futureCalendarDays, to: .now) ?? .now
                ) ?? []
                let selectedCalendarIDs = self?.calendarSelectionStore.selectedCalendarIDs()
                self?.calendarEvents = events.filter { event in
                    selectedCalendarIDs?.contains(event.calendarID) ?? true
                }
                self?.isLoading = false
            } catch {
                self?.isLoading = false
                // 캘린더 권한이 없더라도 일기 목록은 계속 보여줍니다.
                if self?.diaries.isEmpty == true {
                    self?.error = error.localizedDescription
                }
            }
        }
    }

    func createDiary() {
        destination = .editor(makeEditor(mode: .create))
    }

    func createCalendarEvent() {
        destination = .calendarEventEditor(
            CalendarEventEditorFeature(calendarEventRepository: calendarEventRepository) { [weak self] in
                self?.destination = nil
                self?.loadDiaries()
            }
        )
    }

    func showCalendarSettings() {
        destination = .calendarSettings(
            CalendarSettingsFeature(
                calendarEventRepository: calendarEventRepository,
                calendarSelectionStore: calendarSelectionStore,
                onFinished: { [weak self] in self?.loadDiaries() }
            )
        )
    }

    func editDiary(_ diary: Diary) {
        destination = .editor(makeEditor(mode: .edit(diary)))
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

/// 미리보기와 테스트에서 사용하는 메모리 기반 캘린더 저장소입니다.
final class MockCalendarEventRepository: CalendarEventRepositoryProtocol, @unchecked Sendable {
    func fetchCalendars() async throws -> [DeviceCalendar] { [] }
    func fetchEvents(from startDate: Date, to endDate: Date) async throws -> [CalendarEvent] { [] }
    func saveEvent(title: String, startDate: Date, endDate: Date, isAllDay: Bool, calendarID: String) async throws {}
}

final class MockCalendarSelectionStore: CalendarSelectionStoreProtocol, @unchecked Sendable {
    private var calendarIDs: Set<String>?
    private var isVisible = true
    private var days = 180

    func selectedCalendarIDs() -> Set<String>? { calendarIDs }
    func saveSelectedCalendarIDs(_ calendarIDs: Set<String>) { self.calendarIDs = calendarIDs }
    func isCalendarVisible() -> Bool { isVisible }
    func saveCalendarVisible(_ isVisible: Bool) { self.isVisible = isVisible }
    func futureCalendarDays() -> Int { days }
    func saveFutureCalendarDays(_ days: Int) { self.days = days }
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
