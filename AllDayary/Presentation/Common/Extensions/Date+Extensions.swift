import Foundation

extension Date {
    /// 날짜를 "yyyy년 MM월 dd일" 형식으로 포맷
    func formatted(style: DateFormatStyle = .medium) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")

        switch style {
        case .short:
            formatter.dateFormat = "M/d"
        case .medium:
            formatter.dateFormat = "yyyy년 M월 d일"
        case .long:
            formatter.dateFormat = "yyyy년 M월 d일 EEEE"
        case .time:
            formatter.dateFormat = "HH:mm"
        case .dateTime:
            formatter.dateFormat = "yyyy년 M월 d일 HH:mm"
        }

        return formatter.string(from: self)
    }

    /// 날짜를 "2024.01.15" 형식으로 포맷
    var dotFormat: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter.string(from: self)
    }

    /// 날짜를 "1월 15일" 형식으로 포맷
    var shortKorean: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "M월 d일"
        return formatter.string(from: self)
    }

    /// 요일 (월, 화, 수, ...)
    var weekday: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "EEEE"
        return formatter.string(from: self)
    }

    /// 짧은 요일 (월, 화, 수, ...)
    var shortWeekday: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "EEE"
        return formatter.string(from: self)
    }

    /// 오늘인지 확인
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    /// 이번 주인지 확인
    var isThisWeek: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .weekOfYear)
    }

    /// 이번 달인지 확인
    var isThisMonth: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .month)
    }

    /// 이번 해인지 확인
    var isThisYear: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .year)
    }

    /// 날짜의 시작 (00:00:00)
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    /// 날짜의 끝 (23:59:59)
    var endOfDay: Date {
        Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? self
    }

    /// 해당 월의 시작 날짜
    var startOfMonth: Date? {
        let components = Calendar.current.dateComponents([.year, .month], from: self)
        return Calendar.current.date(from: components)
    }

    /// 해당 월의 마지막 날짜
    var endOfMonth: Date? {
        guard let startOfMonth = startOfMonth else { return nil }
        return Calendar.current.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth)
    }

    /// 상대적 시간 표시 (방금 전, 1시간 전, 어제, ...)
    var relativeTime: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.unitsStyle = .full
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}

// MARK: - DateFormatStyle

enum DateFormatStyle {
    case short      // "1/15"
    case medium     // "2024년 1월 15일"
    case long       // "2024년 1월 15일 월요일"
    case time       // "14:30"
    case dateTime   // "2024년 1월 15일 14:30"
}

// MARK: - Calendar Extensions

extension Calendar {
    /// 두 날짜가 같은 날인지 확인
    func isSameDay(_ date1: Date, _ date2: Date) -> Bool {
        isDate(date1, equalTo: date2, toGranularity: .day)
    }

    /// 두 날짜가 같은 월인지 확인
    func isSameMonth(_ date1: Date, _ date2: Date) -> Bool {
        isDate(date1, equalTo: date2, toGranularity: .month)
    }

    /// 해당 월의 일수
    func daysInMonth(for date: Date) -> Int {
        range(of: .day, in: .month, for: date)?.count ?? 0
    }
}
