import Foundation
import SwiftData

/// SwiftData 일기 엔티티
/// 데이터베이스에 저장되는 일기 모델
@Model
final class DiaryEntity {
    @Attribute(.unique) var id: UUID
    var date: Date
    var title: String?
    var content: String
    var mood: String?
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade) var photos: [PhotoEntity]

    init(
        id: UUID,
        date: Date,
        title: String? = nil,
        content: String,
        mood: String? = nil,
        photos: [PhotoEntity] = [],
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

// MARK: - Mapper Extensions

extension DiaryEntity {
    /// SwiftData Entity를 Domain Entity로 변환 (동기 - Swift 6)
    /// MainActor 내부에서만 호출 가능
    @MainActor
    func toDomainSync(photoStorage: any PhotoStorageProtocol) throws -> Diary {
        let domainPhotos = try photos
            .sorted { $0.order < $1.order }
            .map { photoEntity in
                let imageData = try photoStorage.loadPhotoSync(photoEntity.fileName)
                return Photo(
                    id: photoEntity.id,
                    imageData: imageData,
                    caption: photoEntity.caption,
                    order: photoEntity.order
                )
            }

        return Diary(
            id: id,
            date: date,
            title: title,
            content: content,
            mood: mood,
            photos: domainPhotos,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    /// SwiftData Entity를 Domain Entity로 변환 (비동기)
    @available(*, deprecated, message: "Use toDomainSync within MainActor context for Swift 6 compatibility")
    func toDomain(photoStorage: any PhotoStorageProtocol) async throws -> Diary {
        let domainPhotos = try await photos
            .sorted { $0.order < $1.order }
            .asyncMap { photoEntity in
                let imageData = try await photoStorage.loadPhoto(photoEntity.fileName)
                return Photo(
                    id: photoEntity.id,
                    imageData: imageData,
                    caption: photoEntity.caption,
                    order: photoEntity.order
                )
            }

        return Diary(
            id: id,
            date: date,
            title: title,
            content: content,
            mood: mood,
            photos: domainPhotos,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    /// Domain Entity로부터 SwiftData Entity 생성
    static func fromDomain(
        _ diary: Diary,
        photoEntities: [PhotoEntity]
    ) -> DiaryEntity {
        DiaryEntity(
            id: diary.id,
            date: diary.date,
            title: diary.title,
            content: diary.content,
            mood: diary.mood,
            photos: photoEntities,
            createdAt: diary.createdAt,
            updatedAt: diary.updatedAt
        )
    }
}

// MARK: - Helper Extensions

extension Sequence {
    func asyncMap<T>(_ transform: (Element) async throws -> T) async rethrows -> [T] {
        var values = [T]()
        for element in self {
            try await values.append(transform(element))
        }
        return values
    }
}
