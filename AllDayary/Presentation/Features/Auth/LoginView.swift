import SwiftUI

/// 로그인 화면입니다.
struct LoginView: View {
    @Bindable var feature: LoginFeature

    var body: some View {
        ZStack {
            ALDColors.background.ignoresSafeArea()

            VStack(spacing: ALDSpacing.xl) {
                Spacer()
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
                VStack(spacing: ALDSpacing.md) {
                    ALDButton("시작하기", style: .primary, isLoading: feature.isLoading) {
                        feature.login()
                    }
                    Text("테스트 계정으로 로그인됩니다")
                        .font(ALDFonts.caption1)
                        .foregroundColor(ALDColors.textSecondary)
                }
                .padding(.horizontal, ALDSpacing.screenPadding)
                .padding(.bottom, ALDSpacing.xl)
            }
        }
        .alert("로그인 실패", isPresented: Binding(
            get: { feature.error != nil },
            set: { if !$0 { feature.error = nil } }
        )) {
            Button("확인", role: .cancel) { feature.error = nil }
        } message: {
            Text(feature.error ?? "")
        }
    }
}

#Preview {
    LoginView(feature: LoginFeature(authRepository: AuthRepository()))
}
