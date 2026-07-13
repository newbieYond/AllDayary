import SwiftUI

/// AllDayary 컬러 팔레트
/// ALD 접두사 사용 (AllDayary 약어)
enum ALDColors {
    // MARK: - Primary Colors

    /// 주요 브랜드 색상
    static let primary = Color(hex: "007AFF") // iOS 기본 블루

    /// 주요 브랜드 색상 (어두운 버전)
    static let primaryDark = Color(hex: "0051D5")

    /// 보조 색상
    static let secondary = Color(hex: "5856D6") // 보라

    /// 강조 색상 (액션 버튼 등)
    static let accent = Color(hex: "FF9500") // 오렌지

    // MARK: - Background Colors

    /// 기본 배경색
    static let background = Color(hex: "F2F2F7")

    /// 일기 작성 화면 배경색
    static let diaryCanvas = Color(hex: "EAF2F5")

    /// 일기 작성 화면 카드 배경색
    static let diarySurface = Color.white.opacity(0.78)

    /// 일기 작성 화면 주요 텍스트 색상
    static let diaryInk = Color(hex: "355A4A")

    /// 일기 작성 화면 강조 색상
    static let diaryAccent = Color(hex: "D9907D")

    /// 카드/셀 배경색
    static let cardBackground = Color.white

    /// 그룹된 배경색
    static let groupedBackground = Color(hex: "F2F2F7")

    /// 보조 배경색
    static let secondaryBackground = Color(hex: "E5E5EA")

    // MARK: - Text Colors

    /// 기본 텍스트 색상
    static let text = Color(hex: "000000")

    /// 보조 텍스트 색상
    static let textSecondary = Color(hex: "3C3C43").opacity(0.6)

    /// 비활성 텍스트 색상
    static let textTertiary = Color(hex: "3C3C43").opacity(0.3)

    /// 플레이스홀더 텍스트
    static let placeholder = Color(hex: "C7C7CC")

    // MARK: - System Colors

    /// 성공 색상
    static let success = Color(hex: "34C759") // 녹색

    /// 경고 색상
    static let warning = Color(hex: "FF9500") // 오렌지

    /// 오류 색상
    static let error = Color(hex: "FF3B30") // 빨강

    /// 정보 색상
    static let info = Color(hex: "007AFF") // 파랑

    // MARK: - UI Element Colors

    /// 구분선 색상
    static let separator = Color(hex: "C6C6C8")

    /// 테두리 색상
    static let border = Color(hex: "E5E5EA")

    /// 그림자 색상
    static let shadow = Color.black.opacity(0.1)

    /// 오버레이 배경 (모달 등)
    static let overlay = Color.black.opacity(0.4)

    // MARK: - Diary Specific

    /// 일기 날짜 텍스트
    static let diaryDate = Color(hex: "8E8E93")

    /// 사진 캡션 배경
    static let captionBackground = Color.black.opacity(0.6)

    /// 사진 캡션 텍스트
    static let captionText = Color.white
}

// MARK: - Color Extension (Hex Support)

extension Color {
    /// Hex 문자열로부터 Color 생성
    /// - Parameter hex: "#RRGGBB" 또는 "RRGGBB" 형식의 문자열
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 6: // RGB (24-bit)
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: 1
        )
    }
}
