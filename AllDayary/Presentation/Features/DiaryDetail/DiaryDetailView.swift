import SwiftUI

/// 일기 상세보기 화면입니다.
struct DiaryDetailView: View {
    @Bindable var feature: DiaryDetailFeature

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ALDSpacing.md) {
                Text(feature.diary.date.formatted(style: .long))
                    .font(ALDFonts.headline)
                    .foregroundStyle(ALDColors.textSecondary)

                Text(feature.diary.content)
                    .font(ALDFonts.body)
                    .foregroundStyle(ALDColors.text)

                if !feature.diary.photos.isEmpty {
                    VStack(spacing: ALDSpacing.sm) {
                        ForEach(feature.diary.photos) { photo in
                            VStack(alignment: .leading, spacing: ALDSpacing.xs) {
                                if let imageData = photo.imageData,
                                   let uiImage = UIImage(data: imageData) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFit()
                                        .cornerRadius(ALDSpacing.xs)
                                }
                                if !photo.caption.isEmpty {
                                    Text(photo.caption)
                                        .font(ALDFonts.caption1)
                                        .foregroundStyle(ALDColors.textSecondary)
                                }
                            }
                        }
                    }
                }
            }
            .padding(ALDSpacing.screenPadding)
        }
        .background(ALDColors.background)
        .navigationTitle("일기")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("편집") { feature.editDiary() }
            }
        }
        .sheet(item: $feature.editor) { editor in
            NavigationStack { DiaryEditorView(feature: editor) }
        }
    }
}

#Preview {
    NavigationStack {
        DiaryDetailView(feature: DiaryDetailFeature(
            diary: Diary(
                date: .now,
                content: "오늘은 좋은 하루였다. 저녁에는 좋아하는 음악을 들으며 하루를 정리했다.",
                photos: [Photo(caption: "저녁 산책", order: 0)]
            ),
            diaryRepository: MockDiaryRepository(),
            onUpdated: { _ in },
            onDismiss: {}
        ))
    }
}
