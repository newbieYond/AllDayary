import SwiftUI

/// AllDayary 아이콘 이름 (SF Symbols)
enum ALDIcons {
    // MARK: - Navigation

    static let back = "chevron.left"
    static let close = "xmark"
    static let menu = "line.3.horizontal"

    // MARK: - Actions

    static let add = "plus"
    static let edit = "pencil"
    static let delete = "trash"
    static let save = "checkmark"
    static let cancel = "xmark"
    static let share = "square.and.arrow.up"
    static let search = "magnifyingglass"

    // MARK: - Diary

    static let diary = "book.fill"
    static let diaryOutline = "book"
    static let calendar = "calendar"
    static let calendarFill = "calendar.circle.fill"
    static let list = "list.bullet"

    // MARK: - Media

    static let photo = "photo"
    static let photoFill = "photo.fill"
    static let photoOutline = "photo"
    static let camera = "camera"
    static let photoLibrary = "photo.on.rectangle"
    static let photoAdd = "photo.badge.plus"

    // MARK: - Weather

    static let sun = "sun.max.fill"
    static let cloud = "cloud.fill"
    static let rain = "cloud.rain.fill"
    static let snow = "cloud.snow.fill"

    // MARK: - Location

    static let location = "location.fill"
    static let locationOutline = "location"
    static let mapPin = "mappin.circle.fill"

    // MARK: - User

    static let person = "person.fill"
    static let personOutline = "person"
    static let logout = "arrow.right.square"

    // MARK: - UI Elements

    static let checkmark = "checkmark.circle.fill"
    static let error = "exclamationmark.circle.fill"
    static let warning = "exclamationmark.triangle.fill"
    static let info = "info.circle.fill"

    // MARK: - Sorting & Filtering

    static let sortAscending = "arrow.up"
    static let sortDescending = "arrow.down"
    static let filter = "line.3.horizontal.decrease.circle"
}

// MARK: - Icon Helper

extension Image {
    /// SF Symbol 이름으로 Image 생성
    static func icon(_ name: String) -> Image {
        Image(systemName: name)
    }

    /// 일기 아이콘
    static var diary: Image {
        icon(ALDIcons.diary)
    }

    /// 캘린더 아이콘
    static var calendar: Image {
        icon(ALDIcons.calendar)
    }

    /// 사진 아이콘
    static var photo: Image {
        icon(ALDIcons.photo)
    }

    /// 추가 아이콘
    static var add: Image {
        icon(ALDIcons.add)
    }

    /// 편집 아이콘
    static var edit: Image {
        icon(ALDIcons.edit)
    }
}
