import Foundation
import ComposableArchitecture

/// Root Feature - 앱 레벨 네비게이션 코디네이터
@Reducer
struct RootFeature {
    // MARK: - State

    @ObservableState
    struct State: Equatable {
        var isAuthenticated: Bool = false
        var currentUser: User?

        // Child Features
        var login: LoginFeature.State?
    }

    // MARK: - Action

    enum Action: Equatable {
        case onAppear
        case checkAuthStatus
        case authStatusChecked(Bool)

        // Child Actions
        case login(LoginFeature.Action)

        // Navigation
        case loginSuccess(User)
        case logout
    }

    // MARK: - Dependencies

    @Dependency(\.authRepository) var authRepository

    // MARK: - Reducer

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .send(.checkAuthStatus)

            case .checkAuthStatus:
                return .run { send in
                    let isLoggedIn = authRepository.isLoggedIn()
                    await send(.authStatusChecked(isLoggedIn))
                }

            case let .authStatusChecked(isLoggedIn):
                state.isAuthenticated = isLoggedIn

                if isLoggedIn {
                    // 이미 로그인된 상태
                    return .run { send in
                        if let user = try await authRepository.getCurrentUser() {
                            await send(.loginSuccess(user))
                        }
                    }
                } else {
                    // 로그인 필요
                    state.login = LoginFeature.State()
                    return .none
                }

            case .login(.loginResponse(.success(let user))):
                // 로그인 성공
                return .send(.loginSuccess(user))

            case .login:
                // 다른 로그인 액션은 LoginFeature에서 처리
                return .none

            case let .loginSuccess(user):
                state.isAuthenticated = true
                state.currentUser = user
                state.login = nil
                return .none

            case .logout:
                state.isAuthenticated = false
                state.currentUser = nil
                state.login = LoginFeature.State()

                return .run { _ in
                    try await authRepository.logout()
                }
            }
        }
        .ifLet(\.login, action: \.login) {
            LoginFeature()
        }
    }
}
