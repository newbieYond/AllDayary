import Foundation

/// Mock 인증 데이터 소스
/// Phase 1에서 사용하는 간단한 로컬 인증
final class MockAuthDataSource: @unchecked Sendable {
    private let userDefaultsKey = "com.alldayary.mock.user"
    private let userDefaults = UserDefaults.standard

    // MARK: - User Management

    /// Mock 사용자 저장
    func saveUser(_ user: User) {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(UserDTO.from(user)) {
            userDefaults.set(encoded, forKey: userDefaultsKey)
        }
    }

    /// 저장된 사용자 조회
    func loadUser() -> User? {
        guard let data = userDefaults.data(forKey: userDefaultsKey) else {
            return nil
        }

        let decoder = JSONDecoder()
        guard let userDTO = try? decoder.decode(UserDTO.self, from: data) else {
            return nil
        }

        return userDTO.toDomain()
    }

    /// 사용자 정보 삭제 (로그아웃)
    func clearUser() {
        userDefaults.removeObject(forKey: userDefaultsKey)
    }

    /// 로그인 상태 확인
    func isLoggedIn() -> Bool {
        userDefaults.data(forKey: userDefaultsKey) != nil
    }

    // MARK: - Mock Login

    /// Mock 로그인 수행
    func performMockLogin() async throws -> User {
        // 0.5초 딜레이 (실제 네트워크 요청 시뮬레이션)
        try await Task.sleep(nanoseconds: 500_000_000)

        // Mock 사용자 생성
        let user = User.mock

        // 저장
        saveUser(user)

        return user
    }
}

// MARK: - DTO (Data Transfer Object)

private struct UserDTO: Codable {
    let id: String
    let name: String
    let email: String?
    let createdAt: Date

    static func from(_ user: User) -> UserDTO {
        UserDTO(
            id: user.id.uuidString,
            name: user.name,
            email: user.email,
            createdAt: user.createdAt
        )
    }

    func toDomain() -> User {
        User(
            id: UUID(uuidString: id) ?? UUID(),
            name: name,
            email: email,
            createdAt: createdAt
        )
    }
}
