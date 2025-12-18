import SwiftUI

/// AllDayary 간격 시스템
/// 8pt 기반 간격 체계
enum ALDSpacing {
    // MARK: - Base Spacing (8pt Grid)

    /// 최소 간격 (4pt)
    static let xxs: CGFloat = 4

    /// 매우 작은 간격 (8pt)
    static let xs: CGFloat = 8

    /// 작은 간격 (12pt)
    static let sm: CGFloat = 12

    /// 중간 간격 (16pt)
    static let md: CGFloat = 16

    /// 큰 간격 (24pt)
    static let lg: CGFloat = 24

    /// 매우 큰 간격 (32pt)
    static let xl: CGFloat = 32

    /// 초대형 간격 (40pt)
    static let xxl: CGFloat = 40

    // MARK: - Semantic Spacing

    /// 패딩 - 작은 (8pt)
    static let paddingSmall: CGFloat = xs

    /// 패딩 - 기본 (16pt)
    static let padding: CGFloat = md

    /// 패딩 - 큰 (24pt)
    static let paddingLarge: CGFloat = lg

    /// 카드 내부 패딩 (16pt)
    static let cardPadding: CGFloat = md

    /// 화면 가장자리 패딩 (16pt)
    static let screenPadding: CGFloat = md

    /// 섹션 간격 (24pt)
    static let sectionSpacing: CGFloat = lg

    /// 아이템 간격 (12pt)
    static let itemSpacing: CGFloat = sm

    /// 버튼 높이 (50pt)
    static let buttonHeight: CGFloat = 50

    /// 버튼 작은 높이 (44pt)
    static let buttonHeightSmall: CGFloat = 44

    // MARK: - Corner Radius

    /// 작은 모서리 반경 (8pt)
    static let cornerRadiusSmall: CGFloat = 8

    /// 기본 모서리 반경 (12pt)
    static let cornerRadius: CGFloat = 12

    /// 큰 모서리 반경 (16pt)
    static let cornerRadiusLarge: CGFloat = 16

    /// 버튼 모서리 반경 (12pt)
    static let buttonCornerRadius: CGFloat = 12

    /// 카드 모서리 반경 (12pt)
    static let cardCornerRadius: CGFloat = 12

    // MARK: - Icon Sizes

    /// 작은 아이콘 (16pt)
    static let iconSmall: CGFloat = 16

    /// 기본 아이콘 (24pt)
    static let icon: CGFloat = 24

    /// 큰 아이콘 (32pt)
    static let iconLarge: CGFloat = 32

    /// 프로필 이미지 (40pt)
    static let profileImage: CGFloat = 40

    // MARK: - Diary Specific

    /// 일기 로우 높이 (최소)
    static let diaryRowMinHeight: CGFloat = 80

    /// 사진 썸네일 크기 (60pt)
    static let photoThumbnail: CGFloat = 60

    /// 사진 그리드 간격 (8pt)
    static let photoGridSpacing: CGFloat = xs
}

// MARK: - Spacing Modifiers

extension View {
    /// 화면 가장자리 패딩 적용
    func screenPadding() -> some View {
        self.padding(.horizontal, ALDSpacing.screenPadding)
    }

    /// 카드 패딩 적용
    func cardPadding() -> some View {
        self.padding(ALDSpacing.cardPadding)
    }

    /// 카드 스타일 적용 (배경 + 모서리 + 그림자)
    func cardStyle() -> some View {
        self
            .background(ALDColors.cardBackground)
            .cornerRadius(ALDSpacing.cardCornerRadius)
            .shadow(color: ALDColors.shadow, radius: 4, x: 0, y: 2)
    }
}
