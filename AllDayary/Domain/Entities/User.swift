import Foundation

/// 사용자 도메인 모델
struct User: Identifiable, Equatable {
    let id: UUID
    var name: String
    var email: String?
    let createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        email: String? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.createdAt = createdAt
    }
}

extension User {
    /// Mock 사용자 생성 (로컬 테스트용)
    static var mock: User {
        User(
            id: UUID(),
            name: "테스트 사용자",
            email: "test@alldayary.com",
            createdAt: Date()
        )
    }
}
