import Foundation

/// 일기 도메인 모델
struct Diary: Identifiable, Equatable {
    let id: UUID
    var date: Date
    var content: String
    var photos: [Photo]
    let createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        date: Date,
        content: String,
        photos: [Photo] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.date = date
        self.content = content
        self.photos = photos
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

extension Diary {
    /// 일기가 유효한지 검사
    var isValid: Bool {
        !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// 사진이 있는지 확인
    var hasPhotos: Bool {
        !photos.isEmpty
    }

    /// 일기를 업데이트하고 updatedAt 시간을 갱신
    func updated(
        date: Date? = nil,
        content: String? = nil,
        photos: [Photo]? = nil
    ) -> Diary {
        Diary(
            id: self.id,
            date: date ?? self.date,
            content: content ?? self.content,
            photos: photos ?? self.photos,
            createdAt: self.createdAt,
            updatedAt: Date()
        )
    }
}
