import Foundation
import ComposableArchitecture

/// 로그인 Feature (TCA)
@Reducer
struct LoginFeature {
    // MARK: - State

    @ObservableState
    struct State: Equatable {
        var isLoading: Bool = false
        var error: String?
    }

    // MARK: - Action

    enum Action: Equatable {
        case loginButtonTapped
        case loginResponse(Result<User, Error>)
        case dismissError

        static func == (lhs: Action, rhs: Action) -> Bool {
            switch (lhs, rhs) {
            case (.loginButtonTapped, .loginButtonTapped),
                 (.dismissError, .dismissError):
                return true
            case let (.loginResponse(.success(lhsUser)), .loginResponse(.success(rhsUser))):
                return lhsUser == rhsUser
            case let (.loginResponse(.failure(lhsError)), .loginResponse(.failure(rhsError))):
                return lhsError.localizedDescription == rhsError.localizedDescription
            default:
                return false
            }
        }
    }

    // MARK: - Dependencies

    @Dependency(\.authRepository) var authRepository

    // MARK: - Reducer

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .loginButtonTapped:
                state.isLoading = true
                state.error = nil

                return .run { send in
                    await send(.loginResponse(
                        Result {
                            try await authRepository.login()
                        }
                    ))
                }

            case let .loginResponse(.success(user)):
                state.isLoading = false
                // 로그인 성공 - RootFeature에서 처리
                return .none

            case let .loginResponse(.failure(error)):
                state.isLoading = false
                state.error = error.localizedDescription
                return .none

            case .dismissError:
                state.error = nil
                return .none
            }
        }
    }
}

// MARK: - Dependencies

extension DependencyValues {
    var authRepository: AuthRepositoryProtocol {
        get { self[AuthRepositoryKey.self] }
        set { self[AuthRepositoryKey.self] = newValue }
    }
}

private struct AuthRepositoryKey: DependencyKey {
    static let liveValue: AuthRepositoryProtocol = AuthRepository()
    static let testValue: AuthRepositoryProtocol = AuthRepository()
}
