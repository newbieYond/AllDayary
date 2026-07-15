import Foundation

/// 일기 도메인 모델
struct Diary: Identifiable, Equatable {
    let id: UUID
    var date: Date
    var title: String?
    var content: String
    var mood: String?
    var photos: [Photo]
    let createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        date: Date,
        title: String? = nil,
        content: String,
        mood: String? = nil,
        photos: [Photo] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.date = date
        self.title = title
        self.content = content
        self.mood = mood
        self.photos = photos
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

extension Diary {
    /// 일기가 유효한지 검사
    var isValid: Bool {
        if let title {
            return !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        return !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// 사진이 있는지 확인
    var hasPhotos: Bool {
        !photos.isEmpty
    }

    /// 목록에 표시할 제목입니다. 기존 일기는 본문의 첫 줄을 제목으로 사용합니다.
    var displayTitle: String {
        if let title, !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return title
        }
        return content.split(whereSeparator: \.isNewline).first.map(String.init) ?? "제목 없는 일기"
    }

    /// 목록에 표시할 본문 미리보기입니다.
    var displayContent: String {
        guard title == nil else { return content }
        return content.split(whereSeparator: \.isNewline).dropFirst().joined(separator: "\n")
    }

    /// 일기를 업데이트하고 updatedAt 시간을 갱신
    func updated(
        date: Date? = nil,
        title: String? = nil,
        content: String? = nil,
        mood: String? = nil,
        photos: [Photo]? = nil
    ) -> Diary {
        Diary(
            id: self.id,
            date: date ?? self.date,
            title: title ?? self.title,
            content: content ?? self.content,
            mood: mood ?? self.mood,
            photos: photos ?? self.photos,
            createdAt: self.createdAt,
            updatedAt: Date()
        )
    }
}
