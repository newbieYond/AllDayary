import SwiftUI

/// 로딩 인디케이터 뷰
struct LoadingView: View {
    let message: String?

    init(message: String? = nil) {
        self.message = message
    }

    var body: some View {
        VStack(spacing: ALDSpacing.md) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: ALDColors.primary))
                .scaleEffect(1.5)

            if let message = message {
                Text(message)
                    .font(ALDFonts.bodySmall)
                    .foregroundColor(ALDColors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ALDColors.background.opacity(0.9))
    }
}

// MARK: - Preview

#Preview {
    LoadingView(message: "일기를 불러오는 중...")
}
