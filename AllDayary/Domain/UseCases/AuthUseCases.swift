import Foundation

/// 인증 관련 비즈니스 로직을 담당하는 Use Case
struct AuthUseCases {
    private let authRepository: any AuthRepositoryProtocol

    init(authRepository: any AuthRepositoryProtocol) {
        self.authRepository = authRepository
    }

    // MARK: - 로그인

    /// 로그인 (Phase 1에서는 Mock 로그인)
    func login() async throws -> User {
        try await authRepository.login()
    }

    // MARK: - 로그아웃

    /// 로그아웃
    func logout() async throws {
        try await authRepository.logout()
    }

    // MARK: - 사용자 정보

    /// 현재 로그인한 사용자 조회
    func getCurrentUser() async throws -> User? {
        try await authRepository.getCurrentUser()
    }

    /// 로그인 상태 확인
    func isLoggedIn() -> Bool {
        authRepository.isLoggedIn()
    }

    // MARK: - 세션 관리

    /// 사용자 세션 검증
    func validateSession() async throws -> Bool {
        guard authRepository.isLoggedIn() else {
            return false
        }

        // 현재 사용자 정보가 유효한지 확인
        let user = try await authRepository.getCurrentUser()
        return user != nil
    }

    /// 자동 로그인 시도
    func autoLogin() async throws -> User? {
        guard authRepository.isLoggedIn() else {
            return nil
        }

        return try await authRepository.getCurrentUser()
    }
}

// MARK: - Error

enum AuthError: Error, LocalizedError {
    case notLoggedIn
    case loginFailed
    case logoutFailed
    case invalidUser
    case sessionExpired

    var errorDescription: String? {
        switch self {
        case .notLoggedIn:
            return "로그인이 필요합니다."
        case .loginFailed:
            return "로그인에 실패했습니다."
        case .logoutFailed:
            return "로그아웃에 실패했습니다."
        case .invalidUser:
            return "유효하지 않은 사용자입니다."
        case .sessionExpired:
            return "세션이 만료되었습니다. 다시 로그인해주세요."
        }
    }
}
