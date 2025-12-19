import Foundation

/// 인증 저장소 프로토콜
/// Phase 1에서는 Mock 인증을 사용하며, Phase 2+에서 Firebase Auth로 전환 가능
protocol AuthRepositoryProtocol: Sendable {
    /// 현재 로그인한 사용자 조회
    /// - Returns: 현재 사용자 또는 nil
    func getCurrentUser() async throws -> User?

    /// 로그인 (Phase 1에서는 Mock 로그인)
    /// - Returns: 로그인한 사용자
    func login() async throws -> User

    /// 로그아웃
    func logout() async throws

    /// 로그인 상태 확인
    /// - Returns: 로그인 여부
    func isLoggedIn() -> Bool
}
