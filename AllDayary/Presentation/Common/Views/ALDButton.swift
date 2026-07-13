import SwiftUI

/// AllDayary 커스텀 버튼
struct ALDButton: View {
    let title: String
    let style: ButtonStyle
    let isLoading: Bool
    let action: () -> Void

    init(
        _ title: String,
        style: ButtonStyle = .primary,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.style = style
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: ALDSpacing.xs) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: style.foregroundColor))
                } else {
                    Text(title)
                        .font(ALDFonts.button)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: ALDSpacing.buttonHeight)
            .foregroundColor(style.foregroundColor)
            .background(style.backgroundColor, in: RoundedRectangle(cornerRadius: ALDSpacing.buttonCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: ALDSpacing.buttonCornerRadius)
                    .stroke(style.borderColor, lineWidth: 1)
            }
        }
        .disabled(isLoading)
    }

    enum ButtonStyle {
        case primary
        case secondary
        case destructive
        case outline

        var backgroundColor: Color {
            switch self {
            case .primary:
                return ALDColors.diaryInk
            case .secondary:
                return ALDColors.diaryAccent
            case .destructive:
                return ALDColors.error
            case .outline:
                return Color.clear
            }
        }

        var foregroundColor: Color {
            switch self {
            case .primary, .secondary, .destructive:
                return .white
            case .outline:
                return ALDColors.diaryInk
            }
        }

        var borderColor: Color {
            switch self {
            case .outline:
                return ALDColors.diaryInk.opacity(0.3)
            default:
                return .white.opacity(0.35)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: ALDSpacing.md) {
        ALDButton("로그인", style: .primary) { }
        ALDButton("취소", style: .secondary) { }
        ALDButton("삭제", style: .destructive) { }
        ALDButton("더보기", style: .outline) { }
        ALDButton("로딩중...", style: .primary, isLoading: true) { }
    }
    .padding()
}
