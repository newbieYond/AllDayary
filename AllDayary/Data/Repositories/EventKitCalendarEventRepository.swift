@preconcurrency import EventKit
import Foundation

/// EventKit을 통해 기기에 등록된 캘린더와 동기화합니다.
final class EventKitCalendarEventRepository: CalendarEventRepositoryProtocol, @unchecked Sendable {
    private let eventStore = EKEventStore()

    func fetchCalendars() async throws -> [DeviceCalendar] {
        try await requestAccessIfNeeded()

        return eventStore.calendars(for: .event)
            .map {
                DeviceCalendar(
                    id: $0.calendarIdentifier,
                    title: $0.title,
                    canAddEvents: $0.allowsContentModifications
                )
            }
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }

    func fetchEvents(from startDate: Date, to endDate: Date) async throws -> [CalendarEvent] {
        let calendars = try await fetchCalendars()
        guard !calendars.isEmpty else { return [] }

        let calendarIDs = Set(calendars.map(\.id))
        let matchedCalendars = eventStore.calendars(for: .event)
            .filter { calendarIDs.contains($0.calendarIdentifier) }
        let predicate = eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: matchedCalendars)

        return eventStore.events(matching: predicate)
            .map {
                CalendarEvent(
                    id: $0.eventIdentifier,
                    title: $0.title ?? "제목 없는 일정",
                    startDate: $0.startDate,
                    endDate: $0.endDate,
                    isAllDay: $0.isAllDay,
                    calendarID: $0.calendar.calendarIdentifier,
                    calendarName: $0.calendar.title
                )
            }
            .sorted { $0.startDate > $1.startDate }
    }

    func saveEvent(
        title: String,
        startDate: Date,
        endDate: Date,
        isAllDay: Bool,
        calendarID: String
    ) async throws {
        try await requestAccessIfNeeded()
        guard let calendar = eventStore.calendar(withIdentifier: calendarID) else {
            throw CalendarEventError.calendarNotFound
        }

        let event = EKEvent(eventStore: eventStore)
        event.title = title
        event.startDate = startDate
        event.endDate = endDate
        event.isAllDay = isAllDay
        event.calendar = calendar
        try eventStore.save(event, span: .thisEvent)
    }

    private func requestAccessIfNeeded() async throws {
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess:
            return
        case .notDetermined, .writeOnly:
            guard try await eventStore.requestFullAccessToEvents() else {
                throw CalendarEventError.accessDenied
            }
        default:
            throw CalendarEventError.accessDenied
        }
    }
}

enum CalendarEventError: LocalizedError, Equatable {
    case accessDenied
    case calendarNotFound
    case noWritableCalendar

    var errorDescription: String? {
        switch self {
        case .accessDenied: "캘린더 접근을 허용해주세요."
        case .calendarNotFound: "선택한 캘린더를 찾을 수 없습니다."
        case .noWritableCalendar: "기기 설정에서 일정을 추가할 수 있는 캘린더를 설정해주세요."
        }
    }
}
