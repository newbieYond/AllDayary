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
                    .foregroundStyle(ALDColors.diaryInk.opacity(0.7))
            }

            HStack(spacing: ALDSpacing.sm) {
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundStyle(ALDColors.diaryInk.opacity(0.7))
                        .frame(width: ALDSpacing.icon)
                }

                TextField(placeholder, text: $text)
                    .font(ALDFonts.body)
                    .foregroundStyle(ALDColors.diaryInk)
            }
            .padding(ALDSpacing.sm)
            .background(ALDColors.diarySurface, in: RoundedRectangle(cornerRadius: ALDSpacing.cornerRadiusSmall))
            .overlay(
                RoundedRectangle(cornerRadius: ALDSpacing.cornerRadiusSmall)
                    .stroke(ALDColors.diaryInk.opacity(0.18), lineWidth: 1)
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
    .background(ALDColors.diaryCanvas)
}
