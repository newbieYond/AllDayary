import SwiftUI

/// 앱의 최상위 화면입니다.
struct RootView: View {
    let feature: RootFeature

    var body: some View {
        Group {
            if feature.isAuthenticated {
                DiaryListView(feature: feature.diaryListFeature)
            } else {
                LoginView(feature: feature.loginFeature)
            }
        }
        .task {
            feature.loadAuthenticationState()
        }
    }
}

#Preview("로그인 화면") {
    RootView(feature: RootFeature(
        authRepository: AuthRepository(),
        diaryRepository: MockDiaryRepository()
    ))
}
