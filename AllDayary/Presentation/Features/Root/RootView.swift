import SwiftUI

/// 앱의 최상위 화면입니다.
struct RootView: View {
    let feature: RootFeature

    var body: some View {
        DiaryListView(feature: feature.diaryListFeature)
    }
}

#Preview("일기 목록") {
    RootView(feature: RootFeature(diaryRepository: MockDiaryRepository()))
}
