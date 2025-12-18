import SwiftUI
import ComposableArchitecture

/// Root View - 앱의 최상위 뷰
struct RootView: View {
    let store: StoreOf<RootFeature>

    var body: some View {
        WithPerceptionTracking {
            Group {
                if store.isAuthenticated {
                    // 로그인 된 상태 - 메인 화면
                    mainView
                } else if let loginStore = store.scope(state: \.login, action: \.login) {
                    // 로그인 필요 - 로그인 화면
                    LoginView(store: loginStore)
                }
            }
            .onAppear {
                store.send(.onAppear)
            }
        }
    }

    // MARK: - Main View (임시)

    /// 메인 화면 (Step 7에서 DiaryList로 교체 예정)
    private var mainView: some View {
        NavigationStack {
            VStack(spacing: ALDSpacing.lg) {
                Spacer()

                Image.icon(ALDIcons.diary)
                    .font(.system(size: 80))
                    .foregroundColor(ALDColors.primary)

                Text("환영합니다!")
                    .font(ALDFonts.title1)
                    .foregroundColor(ALDColors.text)

                if let user = store.currentUser {
                    Text("\(user.name)님")
                        .font(ALDFonts.headline)
                        .foregroundColor(ALDColors.textSecondary)
                }

                Text("일기 리스트는 Step 7에서 구현됩니다")
                    .font(ALDFonts.bodySmall)
                    .foregroundColor(ALDColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, ALDSpacing.md)

                Spacer()

                // 로그아웃 버튼
                ALDButton("로그아웃", style: .outline) {
                    store.send(.logout)
                }
                .padding(.horizontal, ALDSpacing.screenPadding)
                .padding(.bottom, ALDSpacing.xl)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(ALDColors.background)
            .navigationTitle("AllDayary")
        }
    }
}

// MARK: - Preview

#Preview("Not Authenticated") {
    RootView(
        store: Store(
            initialState: RootFeature.State(
                isAuthenticated: false,
                login: LoginFeature.State()
            )
        ) {
            RootFeature()
        }
    )
}

#Preview("Authenticated") {
    RootView(
        store: Store(
            initialState: RootFeature.State(
                isAuthenticated: true,
                currentUser: User.mock
            )
        ) {
            RootFeature()
        }
    )
}
