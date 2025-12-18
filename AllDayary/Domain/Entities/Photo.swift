import Foundation

/// 사진 도메인 모델
struct Photo: Identifiable, Equatable {
    let id: UUID
    var imageData: Data?
    var caption: String
    var order: Int

    init(
        id: UUID = UUID(),
        imageData: Data? = nil,
        caption: String = "",
        order: Int = 0
    ) {
        self.id = id
        self.imageData = imageData
        self.caption = caption
        self.order = order
    }
}

extension Photo {
    /// 캡션이 있는지 확인
    var hasCaption: Bool {
        !caption.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// 이미지 데이터가 있는지 확인
    var hasImage: Bool {
        imageData != nil && !(imageData?.isEmpty ?? true)
    }

    /// 캡션을 업데이트한 새로운 Photo 반환
    func withCaption(_ newCaption: String) -> Photo {
        Photo(
            id: self.id,
            imageData: self.imageData,
            caption: newCaption,
            order: self.order
        )
    }

    /// 순서를 업데이트한 새로운 Photo 반환
    func withOrder(_ newOrder: Int) -> Photo {
        Photo(
            id: self.id,
            imageData: self.imageData,
            caption: self.caption,
            order: newOrder
        )
    }
}
