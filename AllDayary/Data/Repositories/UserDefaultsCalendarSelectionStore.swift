import Foundation

/// UserDefaults에 캘린더 노출 설정을 저장합니다.
final class UserDefaultsCalendarSelectionStore: CalendarSelectionStoreProtocol, @unchecked Sendable {
    private let key = "selectedCalendarIDs"
    private let isCalendarVisibleKey = "isCalendarVisible"
    private let futureCalendarDaysKey = "futureCalendarDays"
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func selectedCalendarIDs() -> Set<String>? {
        guard let values = userDefaults.stringArray(forKey: key) else { return nil }
        return Set(values)
    }

    func saveSelectedCalendarIDs(_ calendarIDs: Set<String>) {
        userDefaults.set(Array(calendarIDs), forKey: key)
    }

    func isCalendarVisible() -> Bool {
        userDefaults.object(forKey: isCalendarVisibleKey) as? Bool ?? true
    }

    func saveCalendarVisible(_ isVisible: Bool) {
        userDefaults.set(isVisible, forKey: isCalendarVisibleKey)
    }

    func futureCalendarDays() -> Int {
        let days = userDefaults.integer(forKey: futureCalendarDaysKey)
        return days == 0 ? 180 : days
    }

    func saveFutureCalendarDays(_ days: Int) {
        userDefaults.set(days, forKey: futureCalendarDaysKey)
    }
}
