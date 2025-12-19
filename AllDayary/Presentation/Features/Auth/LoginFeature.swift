import Foundation
import Observation

/// 로그인 화면의 상태와 동작을 관리합니다.
@MainActor
@Observable
final class LoginFeature {
    var isLoading = false
    var error: String?
    var onLogin: (@MainActor (User) -> Void)?

    private let authRepository: any AuthRepositoryProtocol

    init(authRepository: any AuthRepositoryProtocol) {
        self.authRepository = authRepository
    }

    func login() {
        guard !isLoading else { return }
        isLoading = true
        error = nil

        Task { [weak self] in
            do {
                guard let self else { return }
                let user = try await authRepository.login()
                isLoading = false
                onLogin?(user)
            } catch {
                self?.isLoading = false
                self?.error = error.localizedDescription
            }
        }
    }
}
