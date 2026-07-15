import Foundation

/// 목록에 노출할 기기 캘린더 선택을 저장합니다.
protocol CalendarSelectionStoreProtocol: Sendable {
    /// 설정을 저장한 적이 없다면 nil을 반환하며, 이 경우 모든 캘린더를 노출합니다.
    func selectedCalendarIDs() -> Set<String>?
    func saveSelectedCalendarIDs(_ calendarIDs: Set<String>)
    func isCalendarVisible() -> Bool
    func saveCalendarVisible(_ isVisible: Bool)
    func futureCalendarDays() -> Int
    func saveFutureCalendarDays(_ days: Int)
}
