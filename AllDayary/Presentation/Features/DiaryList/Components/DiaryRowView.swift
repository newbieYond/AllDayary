import SwiftUI

/// 일기 리스트 아이템 뷰
struct DiaryRowView: View {
    let diary: Diary

    var body: some View {
        HStack(spacing: ALDSpacing.md) {
            // 썸네일 (첫 번째 사진 또는 플레이스홀더)
            thumbnailView

            // 콘텐츠
            VStack(alignment: .leading, spacing: ALDSpacing.xs) {
                // 날짜
                Text(diary.date.formatted(style: .medium))
                    .font(ALDFonts.caption1)
                    .foregroundColor(ALDColors.diaryDate)

                // 내용 미리보기
                Text(diary.content)
                    .font(ALDFonts.body)
                    .foregroundColor(ALDColors.text)
                    .lineLimit(2)

                // 사진 개수
                if !diary.photos.isEmpty {
                    HStack(spacing: ALDSpacing.xxs) {
                        Image.icon(ALDIcons.photo)
                            .font(.system(size: 12))
                            .foregroundColor(ALDColors.textSecondary)

                        Text("\(diary.photos.count)장")
                            .font(ALDFonts.caption2)
                            .foregroundColor(ALDColors.textSecondary)
                    }
                }
            }

            Spacer()

            // 화살표
            Image.icon("chevron.right")
                .font(.system(size: 14))
                .foregroundColor(ALDColors.textTertiary)
        }
        .padding(ALDSpacing.md)
        .background(ALDColors.cardBackground)
        .cornerRadius(ALDSpacing.cardCornerRadius)
    }

    // MARK: - Thumbnail View

    @ViewBuilder
    private var thumbnailView: some View {
        if let firstPhoto = diary.photos.first,
           let imageData = firstPhoto.imageData,
           let uiImage = UIImage(data: imageData) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: ALDSpacing.photoThumbnail, height: ALDSpacing.photoThumbnail)
                .clipped()
                .cornerRadius(ALDSpacing.cornerRadiusSmall)
        } else {
            // 플레이스홀더
            Rectangle()
                .fill(ALDColors.secondaryBackground)
                .frame(width: ALDSpacing.photoThumbnail, height: ALDSpacing.photoThumbnail)
                .cornerRadius(ALDSpacing.cornerRadiusSmall)
                .overlay(
                    Image.icon(ALDIcons.diary)
                        .font(.system(size: 24))
                        .foregroundColor(ALDColors.textTertiary)
                )
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: ALDSpacing.md) {
        DiaryRowView(
            diary: Diary(
                date: Date(),
                content: "오늘은 정말 좋은 하루였다. 친구들과 맛있는 저녁을 먹고 산책도 했다.",
                photos: []
            )
        )

        DiaryRowView(
            diary: Diary(
                date: Date().addingTimeInterval(-86400),
                content: "프로젝트가 잘 진행되고 있어서 기분이 좋다.",
                photos: [
                    Photo(caption: "테스트", order: 0)
                ]
            )
        )
    }
    .padding()
    .background(ALDColors.background)
}
