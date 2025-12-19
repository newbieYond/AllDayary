import SwiftUI

/// 일기 작성·수정 화면입니다.
struct DiaryEditorView: View {
    @Bindable var feature: DiaryEditorFeature
    @FocusState private var isContentFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ALDSpacing.md) {
                dateSection
                contentSection
                photoSection
            }
            .padding(ALDSpacing.screenPadding)
        }
        .background(ALDColors.background)
        .navigationTitle(feature.mode.diary == nil ? "일기 작성" : "일기 수정")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("취소") { feature.cancel() }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("저장") { feature.save() }
                    .disabled(!feature.canSave)
            }
        }
        .loadingOverlay(isLoading: feature.isLoading)
        .alert("오류", isPresented: Binding(
            get: { feature.error != nil },
            set: { if !$0 { feature.error = nil } }
        )) {
            Button("확인", role: .cancel) { feature.error = nil }
        } message: {
            Text(feature.error ?? "")
        }
        .onAppear { isContentFocused = feature.mode.diary == nil }
    }

    private var dateSection: some View {
        VStack(alignment: .leading, spacing: ALDSpacing.xs) {
            Text("날짜")
                .font(ALDFonts.caption1)
                .foregroundStyle(ALDColors.textSecondary)
            DatePicker("", selection: $feature.date, displayedComponents: [.date])
                .datePickerStyle(.compact)
                .labelsHidden()
        }
    }

    private var contentSection: some View {
        VStack(alignment: .leading, spacing: ALDSpacing.xs) {
            Text("내용")
                .font(ALDFonts.caption1)
                .foregroundStyle(ALDColors.textSecondary)
            TextEditor(text: $feature.content)
                .font(ALDFonts.body)
                .frame(minHeight: 200)
                .padding(ALDSpacing.xs)
                .background(Color.secondary.opacity(0.1))
                .cornerRadius(ALDSpacing.xs)
                .focused($isContentFocused)
        }
    }

    private var photoSection: some View {
        VStack(alignment: .leading, spacing: ALDSpacing.xs) {
            HStack {
                Text("사진")
                    .font(ALDFonts.caption1)
                    .foregroundStyle(ALDColors.textSecondary)
                Spacer()
                Button {} label: {
                    Image.icon(ALDIcons.add).imageScale(.small)
                }
                .accessibilityLabel("사진 추가")
            }
            if !feature.photos.isEmpty {
                VStack(spacing: ALDSpacing.sm) {
                    ForEach(feature.photos) { photo in
                        PhotoCaptionCard(
                            image: photo.imageData.flatMap(UIImage.init(data:)),
                            caption: photo.caption,
                            onCaptionChange: { feature.updatePhotoCaption(id: photo.id, caption: $0) },
                            onDelete: { feature.deletePhoto(id: photo.id) }
                        )
                    }
                }
            }
        }
    }
}
