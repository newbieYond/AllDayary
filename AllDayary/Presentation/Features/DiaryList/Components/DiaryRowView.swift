import SwiftUI

/// 일기 리스트 아이템 뷰
struct DiaryRowView: View {
    let diary: Diary

    var body: some View {
        HStack(spacing: ALDSpacing.md) {
            // 사진 썸네일
            thumbnailView

            // 콘텐츠
            VStack(alignment: .leading, spacing: ALDSpacing.xs) {
                HStack(spacing: ALDSpacing.xs) {
                    Text(diary.date.formatted(style: .medium))
                        .font(ALDFonts.caption1)
                        .foregroundStyle(ALDColors.diaryInk.opacity(0.65))

                    Text(diary.mood ?? "🙂")
                        .font(.system(size: 16))
                        .accessibilityLabel("기분 \(diary.mood ?? "🙂")")
                }

                Text(diary.displayTitle)
                    .font(ALDFonts.body.weight(.bold))
                    .foregroundStyle(ALDColors.diaryInk)
                    .lineLimit(1)

                if !diary.displayContent.isEmpty {
                    Text(diary.displayContent)
                    .font(ALDFonts.body)
                    .foregroundStyle(ALDColors.diaryInk)
                    .lineLimit(2)
                }
            }

            Spacer()

            // 화살표
            Image.icon("chevron.right")
                .font(.system(size: 14))
                .foregroundStyle(ALDColors.diaryInk.opacity(0.35))
        }
        .padding(ALDSpacing.md)
        .background(ALDColors.diarySurface, in: RoundedRectangle(cornerRadius: ALDSpacing.cardCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: ALDSpacing.cardCornerRadius)
                .stroke(.white.opacity(0.85), lineWidth: 1)
        }
        .shadow(color: ALDColors.diaryInk.opacity(0.06), radius: 10, y: 5)
    }

    // MARK: - Thumbnail View

    @ViewBuilder
    private var thumbnailView: some View {
        if !diary.photos.isEmpty {
            ZStack(alignment: .bottomTrailing) {
                ZStack(alignment: .bottomLeading) {
                    ForEach(Array(diary.photos.prefix(3).indices.reversed()), id: \.self) { index in
                        photoCard(diary.photos[index])
                            .offset(x: CGFloat(index) * 4, y: -CGFloat(index) * 3)
                    }
                }
                .frame(width: ALDSpacing.photoThumbnail + 8, height: ALDSpacing.photoThumbnail)

                Text("\(diary.photos.count)장")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(ALDColors.diaryInk.opacity(0.78), in: Capsule())
                    .offset(x: 3, y: 3)
            }
        } else {
            // 플레이스홀더
            Rectangle()
            .fill(ALDColors.diaryInk.opacity(0.1))
                .frame(width: ALDSpacing.photoThumbnail, height: ALDSpacing.photoThumbnail)
                .cornerRadius(ALDSpacing.cornerRadiusSmall)
                .overlay(
                    Image.icon(ALDIcons.diary)
                        .font(.system(size: 24))
                        .foregroundStyle(ALDColors.diaryInk.opacity(0.4))
                )
        }
    }

    @ViewBuilder
    private func photoCard(_ photo: Photo) -> some View {
        if let imageData = photo.imageData, let uiImage = UIImage(data: imageData) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: ALDSpacing.photoThumbnail, height: ALDSpacing.photoThumbnail)
                .clipped()
                .cornerRadius(ALDSpacing.cornerRadiusSmall)
                .overlay {
                    RoundedRectangle(cornerRadius: ALDSpacing.cornerRadiusSmall)
                        .stroke(.white, lineWidth: 2)
                }
        } else {
            Rectangle()
                .fill(ALDColors.diaryInk.opacity(0.1))
                .frame(width: ALDSpacing.photoThumbnail, height: ALDSpacing.photoThumbnail)
                .cornerRadius(ALDSpacing.cornerRadiusSmall)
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
    .background(ALDColors.diaryCanvas)
}
