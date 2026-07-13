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
                .progressViewStyle(CircularProgressViewStyle(tint: ALDColors.diaryAccent))
                .scaleEffect(1.5)

            if let message = message {
                Text(message)
                    .font(ALDFonts.bodySmall)
                    .foregroundStyle(ALDColors.diaryInk.opacity(0.7))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ALDColors.diaryCanvas.opacity(0.92))
    }
}

// MARK: - Preview

#Preview {
    LoadingView(message: "일기를 불러오는 중...")
}
