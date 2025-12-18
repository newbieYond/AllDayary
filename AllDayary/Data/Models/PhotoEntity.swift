import Foundation
import SwiftData

/// SwiftData 사진 엔티티
/// 데이터베이스에 저장되는 사진 메타데이터 모델
/// 실제 이미지 데이터는 파일 시스템에 저장되며, 여기서는 파일명만 저장
@Model
final class PhotoEntity {
    @Attribute(.unique) var id: UUID
    var fileName: String  // 로컬 파일 시스템의 파일명
    var caption: String
    var order: Int
    var createdAt: Date

    var diary: DiaryEntity?

    init(
        id: UUID,
        fileName: String,
        caption: String,
        order: Int,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.fileName = fileName
        self.caption = caption
        self.order = order
        self.createdAt = createdAt
    }
}

// MARK: - Mapper Extensions

extension PhotoEntity {
    /// SwiftData Entity를 Domain Entity로 변환
    func toDomain(imageData: Data?) -> Photo {
        Photo(
            id: id,
            imageData: imageData,
            caption: caption,
            order: order
        )
    }

    /// Domain Photo로부터 SwiftData Entity 생성 (파일명 필요)
    static func fromDomain(
        _ photo: Photo,
        fileName: String
    ) -> PhotoEntity {
        PhotoEntity(
            id: photo.id,
            fileName: fileName,
            caption: photo.caption,
            order: photo.order
        )
    }
}
