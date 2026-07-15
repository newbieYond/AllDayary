import Foundation

/// 기기에서 동기화된 캘린더 일정을 다루는 저장소입니다.
protocol CalendarEventRepositoryProtocol: Sendable {
    func fetchCalendars() async throws -> [DeviceCalendar]
    func fetchEvents(from startDate: Date, to endDate: Date) async throws -> [CalendarEvent]
    func saveEvent(
        title: String,
        startDate: Date,
        endDate: Date,
        isAllDay: Bool,
        calendarID: String
    ) async throws
}
