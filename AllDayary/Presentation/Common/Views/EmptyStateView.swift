import SwiftUI

/// 빈 상태 뷰 (Empty State)
struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?

    init(
        icon: String,
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    var body: some View {
        VStack(spacing: ALDSpacing.lg) {
            Spacer()

            Image(systemName: icon)
                .font(.system(size: 64))
                .foregroundStyle(ALDColors.diaryAccent)

            VStack(spacing: ALDSpacing.xs) {
                Text(title)
                    .font(ALDFonts.title3)
                    .foregroundStyle(ALDColors.diaryInk)

                Text(message)
                    .font(ALDFonts.bodySmall)
                    .foregroundStyle(ALDColors.diaryInk.opacity(0.7))
                    .multilineTextAlignment(.center)
            }

            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(ALDFonts.button)
                        .foregroundColor(.white)
                        .frame(width: 200, height: ALDSpacing.buttonHeightSmall)
                        .background(ALDColors.diaryInk, in: RoundedRectangle(cornerRadius: ALDSpacing.buttonCornerRadius))
                }
                .padding(.top, ALDSpacing.md)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(ALDSpacing.xl)
        .background(ALDColors.diaryCanvas)
    }
}

// MARK: - Presets

extension EmptyStateView {
    /// 일기가 없는 상태
    static func noDiaries(action: @escaping () -> Void) -> EmptyStateView {
        EmptyStateView(
            icon: ALDIcons.diaryOutline,
            title: "작성된 일기가 없습니다",
            message: "첫 일기를 작성해보세요!",
            actionTitle: "일기 작성하기",
            action: action
        )
    }

    /// 검색 결과가 없는 상태
    static func noSearchResults() -> EmptyStateView {
        EmptyStateView(
            icon: ALDIcons.search,
            title: "검색 결과가 없습니다",
            message: "다른 키워드로 검색해보세요"
        )
    }

    /// 사진이 없는 상태
    static func noPhotos() -> EmptyStateView {
        EmptyStateView(
            icon: ALDIcons.photoOutline,
            title: "사진이 없습니다",
            message: "사진을 추가하여 추억을 기록하세요"
        )
    }
}

// MARK: - Preview

#Preview {
    EmptyStateView.noDiaries { }
}
