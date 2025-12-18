import SwiftUI

/// AllDayary 타이포그래피 시스템
enum ALDFonts {
    // MARK: - Title Fonts

    /// 큰 제목 (Navigation Bar 등)
    static let largeTitle = Font.system(size: 34, weight: .bold, design: .default)

    /// 제목 1
    static let title1 = Font.system(size: 28, weight: .bold, design: .default)

    /// 제목 2
    static let title2 = Font.system(size: 22, weight: .bold, design: .default)

    /// 제목 3
    static let title3 = Font.system(size: 20, weight: .semibold, design: .default)

    // MARK: - Headline Fonts

    /// 헤드라인
    static let headline = Font.system(size: 17, weight: .semibold, design: .default)

    /// 서브헤드라인
    static let subheadline = Font.system(size: 15, weight: .regular, design: .default)

    // MARK: - Body Fonts

    /// 본문 텍스트
    static let body = Font.system(size: 17, weight: .regular, design: .default)

    /// 본문 텍스트 (강조)
    static let bodyBold = Font.system(size: 17, weight: .semibold, design: .default)

    /// 본문 텍스트 (작은 크기)
    static let bodySmall = Font.system(size: 15, weight: .regular, design: .default)

    // MARK: - Caption Fonts

    /// 캡션 1
    static let caption1 = Font.system(size: 12, weight: .regular, design: .default)

    /// 캡션 2 (더 작은 캡션)
    static let caption2 = Font.system(size: 11, weight: .regular, design: .default)

    // MARK: - Special Fonts

    /// 버튼 텍스트
    static let button = Font.system(size: 17, weight: .semibold, design: .default)

    /// 버튼 텍스트 (작은 크기)
    static let buttonSmall = Font.system(size: 15, weight: .semibold, design: .default)

    /// 날짜 표시
    static let dateDisplay = Font.system(size: 15, weight: .medium, design: .default)

    /// 일기 내용 (읽기 편한 폰트)
    static let diaryContent = Font.system(size: 17, weight: .regular, design: .default)

    /// 사진 캡션
    static let photoCaption = Font.system(size: 13, weight: .regular, design: .default)

    // MARK: - Monospaced Fonts (필요 시)

    /// 고정폭 폰트
    static let monospaced = Font.system(size: 15, weight: .regular, design: .monospaced)
}

// MARK: - Font Modifiers

extension View {
    /// 큰 제목 스타일 적용
    func largeTitleStyle() -> some View {
        self.font(ALDFonts.largeTitle)
    }

    /// 제목 스타일 적용
    func titleStyle() -> some View {
        self.font(ALDFonts.title2)
    }

    /// 헤드라인 스타일 적용
    func headlineStyle() -> some View {
        self.font(ALDFonts.headline)
    }

    /// 본문 스타일 적용
    func bodyStyle() -> some View {
        self.font(ALDFonts.body)
    }

    /// 캡션 스타일 적용
    func captionStyle() -> some View {
        self.font(ALDFonts.caption1)
            .foregroundColor(ALDColors.textSecondary)
    }

    /// 일기 내용 스타일 적용
    func diaryContentStyle() -> some View {
        self.font(ALDFonts.diaryContent)
            .foregroundColor(ALDColors.text)
            .lineSpacing(6)
    }
}
