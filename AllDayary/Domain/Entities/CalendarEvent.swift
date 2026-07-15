import Foundation

/// 기기 캘린더에서 가져온 일정입니다.
struct CalendarEvent: Identifiable, Equatable {
    let id: String
    let title: String
    let startDate: Date
    let endDate: Date
    let isAllDay: Bool
    let calendarID: String
    let calendarName: String
}

/// 새 일정을 저장할 수 있는 기기 캘린더입니다.
struct DeviceCalendar: Identifiable, Equatable {
    let id: String
    let title: String
    let canAddEvents: Bool
}
