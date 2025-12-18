import SwiftUI
import ComposableArchitecture

/// 로그인 화면
struct LoginView: View {
    let store: StoreOf<LoginFeature>

    var body: some View {
        WithPerceptionTracking {
            ZStack {
                // 배경
                ALDColors.background
                    .ignoresSafeArea()

                // 콘텐츠
                VStack(spacing: ALDSpacing.xl) {
                    Spacer()

                    // 로고 & 제목
                    VStack(spacing: ALDSpacing.md) {
                        Image.icon(ALDIcons.diary)
                            .font(.system(size: 80))
                            .foregroundColor(ALDColors.primary)

                        Text("AllDayary")
                            .font(ALDFonts.largeTitle)
                            .foregroundColor(ALDColors.text)

                        Text("일상의 모든 순간을 기록하세요")
                            .font(ALDFonts.bodySmall)
                            .foregroundColor(ALDColors.textSecondary)
                    }

                    Spacer()

                    // 로그인 버튼
                    VStack(spacing: ALDSpacing.md) {
                        ALDButton(
                            "시작하기",
                            style: .primary,
                            isLoading: store.isLoading
                        ) {
                            store.send(.loginButtonTapped)
                        }

                        Text("테스트 계정으로 로그인됩니다")
                            .font(ALDFonts.caption1)
                            .foregroundColor(ALDColors.textSecondary)
                    }
                    .padding(.horizontal, ALDSpacing.screenPadding)
                    .padding(.bottom, ALDSpacing.xl)
                }
            }
            .alert(
                "로그인 실패",
                isPresented: Binding(
                    get: { store.error != nil },
                    set: { if !$0 { store.send(.dismissError) } }
                )
            ) {
                Button("확인") {
                    store.send(.dismissError)
                }
            } message: {
                if let error = store.error {
                    Text(error)
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    LoginView(
        store: Store(initialState: LoginFeature.State()) {
            LoginFeature()
        }
    )
}
