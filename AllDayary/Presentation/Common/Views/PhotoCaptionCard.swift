import SwiftUI

/// 사진과 캡션을 표시하는 카드
struct PhotoCaptionCard: View {
    let image: UIImage?
    let caption: String
    let onCaptionChange: ((String) -> Void)?

    @State private var editingCaption: String

    init(
        image: UIImage?,
        caption: String,
        onCaptionChange: ((String) -> Void)? = nil
    ) {
        self.image = image
        self.caption = caption
        self.onCaptionChange = onCaptionChange
        self._editingCaption = State(initialValue: caption)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: ALDSpacing.sm) {
            // 사진
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 200)
                    .clipped()
                    .cornerRadius(ALDSpacing.cornerRadius)
            } else {
                // 플레이스홀더
                Rectangle()
                    .fill(ALDColors.secondaryBackground)
                    .frame(maxWidth: .infinity)
                    .frame(height: 200)
                    .cornerRadius(ALDSpacing.cornerRadius)
                    .overlay(
                        Image.icon(ALDIcons.photo)
                            .font(.system(size: 48))
                            .foregroundColor(ALDColors.textTertiary)
                    )
            }

            // 캡션
            if let onCaptionChange = onCaptionChange {
                // 편집 가능
                TextField("사진 설명을 입력하세요", text: $editingCaption, axis: .vertical)
                    .font(ALDFonts.photoCaption)
                    .foregroundStyle(ALDColors.textSecondary)
                    .lineSpacing(ALDSpacing.xxs)
                    .lineLimit(1...5)
                    .padding(.vertical, ALDSpacing.xs)
                    .onChange(of: editingCaption) { _, newValue in
                        onCaptionChange(newValue)
                    }
                .accessibilityLabel("사진 설명")
            } else if !caption.isEmpty {
                // 읽기 전용
                Text(caption)
                    .font(ALDFonts.photoCaption)
                    .foregroundColor(ALDColors.textSecondary)
            }
        }
        .padding(ALDSpacing.sm)
        .cardStyle()
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: ALDSpacing.md) {
        PhotoCaptionCard(
            image: PreviewDiaryData.diary.photos[0].imageData.flatMap(UIImage.init(data:)),
            caption: PreviewDiaryData.diary.photos[0].caption,
            onCaptionChange: { _ in }
        )

        PhotoCaptionCard(
            image: PreviewDiaryData.diary.photos[1].imageData.flatMap(UIImage.init(data:)),
            caption: PreviewDiaryData.diary.photos[1].caption
        )
    }
    .padding()
    .background(ALDColors.background)
}
