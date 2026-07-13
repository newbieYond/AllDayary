import Observation

/// 앱의 최상위 기능 상태를 관리합니다.
@MainActor
@Observable
final class RootFeature {
    let diaryListFeature: DiaryListFeature

    init(diaryRepository: any DiaryRepositoryProtocol) {
        self.diaryListFeature = DiaryListFeature(diaryRepository: diaryRepository)
    }
}
