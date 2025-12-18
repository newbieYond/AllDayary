import SwiftUI

/// AllDayary 커스텀 텍스트 필드
struct ALDTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let icon: String?

    init(
        _ title: String = "",
        placeholder: String,
        text: Binding<String>,
        icon: String? = nil
    ) {
        self.title = title
        self.placeholder = placeholder
        self._text = text
        self.icon = icon
    }

    var body: some View {
        VStack(alignment: .leading, spacing: ALDSpacing.xs) {
            if !title.isEmpty {
                Text(title)
                    .font(ALDFonts.subheadline)
                    .foregroundColor(ALDColors.textSecondary)
            }

            HStack(spacing: ALDSpacing.sm) {
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundColor(ALDColors.textSecondary)
                        .frame(width: ALDSpacing.icon)
                }

                TextField(placeholder, text: $text)
                    .font(ALDFonts.body)
                    .foregroundColor(ALDColors.text)
            }
            .padding(ALDSpacing.sm)
            .background(ALDColors.cardBackground)
            .cornerRadius(ALDSpacing.cornerRadiusSmall)
            .overlay(
                RoundedRectangle(cornerRadius: ALDSpacing.cornerRadiusSmall)
                    .stroke(ALDColors.border, lineWidth: 1)
            )
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: ALDSpacing.md) {
        ALDTextField(
            "이메일",
            placeholder: "example@email.com",
            text: .constant(""),
            icon: "envelope"
        )

        ALDTextField(
            placeholder: "검색...",
            text: .constant(""),
            icon: "magnifyingglass"
        )

        ALDTextField(
            "이름",
            placeholder: "이름을 입력하세요",
            text: .constant("홍길동")
        )
    }
    .padding()
    .background(ALDColors.background)
}
