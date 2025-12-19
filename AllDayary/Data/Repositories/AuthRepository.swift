import Foundation

/// 인증 저장소 구현
/// Domain의 AuthRepositoryProtocol을 구현하여 Mock 인증 제공
final class AuthRepository: AuthRepositoryProtocol, @unchecked Sendable {
    private let mockAuthDataSource: MockAuthDataSource

    init(mockAuthDataSource: MockAuthDataSource = MockAuthDataSource()) {
        self.mockAuthDataSource = mockAuthDataSource
    }

    // MARK: - AuthRepositoryProtocol Implementation

    /// 현재 로그인한 사용자 조회
    func getCurrentUser() async throws -> User? {
        mockAuthDataSource.loadUser()
    }

    /// 로그인 (Mock)
    func login() async throws -> User {
        try await mockAuthDataSource.performMockLogin()
    }

    /// 로그아웃
    func logout() async throws {
        mockAuthDataSource.clearUser()
    }

    /// 로그인 상태 확인
    func isLoggedIn() -> Bool {
        mockAuthDataSource.isLoggedIn()
    }
}
