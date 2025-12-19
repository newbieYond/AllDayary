import Foundation
import Observation

/// 앱 레벨 인증 상태와 화면 전환을 관리합니다.
@MainActor
@Observable
final class RootFeature {
    var isAuthenticated = false
    var currentUser: User?
    let loginFeature: LoginFeature
    let diaryListFeature: DiaryListFeature

    private let authRepository: any AuthRepositoryProtocol

    init(
        authRepository: any AuthRepositoryProtocol,
        diaryRepository: any DiaryRepositoryProtocol
    ) {
        self.authRepository = authRepository
        self.diaryListFeature = DiaryListFeature(diaryRepository: diaryRepository)
        self.loginFeature = LoginFeature(authRepository: authRepository)
        self.loginFeature.onLogin = { [weak self] user in
            self?.completeLogin(user)
        }
    }

    func loadAuthenticationState() {
        let isLoggedIn = authRepository.isLoggedIn()
        isAuthenticated = isLoggedIn

        guard isLoggedIn else { return }

        Task { [weak self] in
            do {
                guard let user = try await self?.authRepository.getCurrentUser() else { return }
                self?.completeLogin(user)
            } catch {
                self?.isAuthenticated = false
            }
        }
    }

    func logout() {
        Task { [weak self] in
            do {
                try await self?.authRepository.logout()
            } catch {
                return
            }
            self?.isAuthenticated = false
            self?.currentUser = nil
        }
    }

    private func completeLogin(_ user: User) {
        currentUser = user
        isAuthenticated = true
    }
}
