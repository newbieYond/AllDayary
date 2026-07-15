import SwiftUI
import PhotosUI

/// 일기 작성·수정 화면입니다.
struct DiaryEditorView: View {
    @Bindable var feature: DiaryEditorFeature
    @FocusState private var isContentFocused: Bool
    @State private var selectedPhotoItems: [PhotosPickerItem] = []

    var body: some View {
        ZStack {
            ALDColors.diaryCanvas.ignoresSafeArea()

            VStack(spacing: 0) {
                DiaryEditorHeader(
                    canSave: feature.canSave,
                    isSaving: feature.isLoading,
                    onCancel: feature.cancel,
                    onSave: feature.save
                )
                .padding(.horizontal, ALDSpacing.screenPadding)
                .padding(.top, ALDSpacing.screenPadding)
                .padding(.bottom, ALDSpacing.xs)

                ScrollView {
                    VStack(spacing: ALDSpacing.lg) {
                    DiaryEntryComposer(
                        date: $feature.date,
                        title: $feature.title,
                        mood: $feature.mood,
                        content: $feature.content,
                        isContentFocused: $isContentFocused
                    )

                    DiaryEditorPhotoSection(
                        photos: feature.photos,
                        selectedPhotoItems: $selectedPhotoItems,
                        isImportingPhotos: feature.isImportingPhotos,
                        onCaptionChange: feature.updatePhotoCaption
                    )
                    }
                    .padding(.horizontal, ALDSpacing.screenPadding)
                    .padding(.bottom, ALDSpacing.screenPadding)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .loadingOverlay(isLoading: feature.isLoading)
        .alert("오류", isPresented: Binding(
            get: { feature.error != nil },
            set: { if !$0 { feature.error = nil } }
        )) {
            Button("확인", role: .cancel) { feature.error = nil }
        } message: {
            Text(feature.error ?? "")
        }
        .task(id: feature.mode.diary == nil) {
            guard feature.mode.diary == nil else { return }
            try? await Task.sleep(for: .milliseconds(250))
            isContentFocused = true
        }
        .onChange(of: selectedPhotoItems) { _, items in
            guard !items.isEmpty else { return }

            Task { @MainActor in
                feature.startPhotoImport()

                var imageDataItems: [Data] = []
                var failedCount = 0

                for item in items {
                    do {
                        guard let imageData = try await item.loadTransferable(type: Data.self) else {
                            failedCount += 1
                            continue
                        }
                        imageDataItems.append(imageData)
                    } catch {
                        failedCount += 1
                    }
                }

                feature.finishPhotoImport(
                    imageDataItems: imageDataItems,
                    failedCount: failedCount
                )
                selectedPhotoItems = []
            }
        }
    }
}

/// 일기 작성 화면의 한 줄 헤더입니다.
private struct DiaryEditorHeader: View {
    let canSave: Bool
    let isSaving: Bool
    let onCancel: () -> Void
    let onSave: () -> Void

    var body: some View {
        HStack {
            Button(action: onCancel) {
                Image.icon(ALDIcons.close)
                    .font(.system(size: ALDSpacing.iconSmall, weight: .semibold))
                    .frame(width: 40, height: 40)
                    .foregroundStyle(ALDColors.diaryInk)
                    .background(ALDColors.diarySurface, in: Circle())
                    .overlay {
                        Circle()
                            .stroke(ALDColors.diaryInk.opacity(0.12), lineWidth: 1)
                    }
            }
            .accessibilityLabel("작성 취소")

            Spacer()

            Label("AllDayary", systemImage: "leaf.fill")
                .font(.system(size: 22, weight: .semibold, design: .serif))
                .foregroundStyle(ALDColors.diaryInk)
                .labelStyle(.titleAndIcon)

            Spacer()

            Button(action: onSave) {
                Image.icon(ALDIcons.save)
                    .font(.system(size: ALDSpacing.icon, weight: .semibold))
                    .frame(width: 40, height: 40)
                    .background(ALDColors.diaryAccent, in: Circle())
                    .foregroundStyle(.white)
            }
            .disabled(!canSave || isSaving)
            .accessibilityLabel("일기 저장")
        }
    }
}

/// 날짜, 감정, 본문을 입력하는 일기 카드입니다.
private struct DiaryEntryComposer: View {
    @Binding var date: Date
    @Binding var title: String
    @Binding var mood: String?
    @Binding var content: String
    var isContentFocused: FocusState<Bool>.Binding

    private let moods = [
        MoodOption(emoji: "😊", label: "기분 좋아요"),
        MoodOption(emoji: "🥰", label: "행복해요"),
        MoodOption(emoji: "😌", label: "평온해요"),
        MoodOption(emoji: "🤔", label: "생각이 많아요"),
        MoodOption(emoji: "🥹", label: "뭉클해요"),
        MoodOption(emoji: "😔", label: "아쉬워요"),
        MoodOption(emoji: "😢", label: "속상해요"),
        MoodOption(emoji: "😤", label: "답답해요"),
        MoodOption(emoji: "😴", label: "피곤해요"),
        MoodOption(emoji: "🌿", label: "여유로워요"),
        MoodOption(emoji: "☕️", label: "소소해요"),
        MoodOption(emoji: "✨", label: "설레요")
    ]
    @State private var isShowingDatePicker = false
    @State private var isShowingMoodPicker = false

    var body: some View {
        VStack(alignment: .leading, spacing: ALDSpacing.md) {
            HStack(spacing: ALDSpacing.sm) {
                Button {
                    isShowingDatePicker = true
                } label: {
                    HStack(spacing: ALDSpacing.xs) {
                        Image.icon(ALDIcons.calendarFill)
                            .foregroundStyle(ALDColors.diaryAccent)

                        Text(date.formatted(.dateTime
                            .locale(Locale(identifier: "ko_KR"))
                            .year()
                            .month(.wide)
                            .day()
                            .weekday(.wide)
                        ))
                        .font(ALDFonts.dateDisplay)
                        .foregroundStyle(ALDColors.diaryInk)

                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(ALDColors.diaryInk.opacity(0.55))
                    }
                    .padding(.horizontal, ALDSpacing.sm)
                    .padding(.vertical, ALDSpacing.xs)
                    .background(ALDColors.diaryCanvas.opacity(0.72), in: Capsule())
                    .overlay {
                        Capsule()
                            .stroke(ALDColors.diaryInk.opacity(0.1), lineWidth: 1)
                    }
                }
                .accessibilityLabel("날짜 선택")

                Spacer()

                Button {
                    isShowingMoodPicker.toggle()
                } label: {
                    Text(mood ?? "🙂")
                        .font(.system(size: 24))
                        .frame(width: 40, height: 40)
                        .background(ALDColors.diaryCanvas.opacity(0.7), in: Circle())
                }
                .accessibilityLabel("오늘의 기분 선택")
            }

            Divider()
                .overlay(ALDColors.diaryInk.opacity(0.12))

            TextField("제목", text: $title)
                .font(ALDFonts.title3)
                .foregroundStyle(ALDColors.diaryInk)
                .textInputAutocapitalization(.sentences)
                .accessibilityLabel("일기 제목")

            Divider()
                .overlay(ALDColors.diaryInk.opacity(0.12))

            if isShowingMoodPicker {
                VStack(alignment: .leading, spacing: ALDSpacing.xs) {
                    Text("오늘의 기분")
                        .font(ALDFonts.caption1)
                        .foregroundStyle(ALDColors.diaryInk.opacity(0.65))

                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: ALDSpacing.xs), count: 6),
                        spacing: ALDSpacing.xs
                    ) {
                        ForEach(moods) { option in
                            Button {
                                mood = option.emoji
                                isShowingMoodPicker = false
                            } label: {
                                Text(option.emoji)
                                    .font(.system(size: 24))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 42)
                                    .background(
                                        mood == option.emoji ? ALDColors.diaryAccent.opacity(0.22) : ALDColors.diaryCanvas.opacity(0.62),
                                        in: RoundedRectangle(cornerRadius: ALDSpacing.cornerRadiusSmall)
                                    )
                                    .overlay {
                                        RoundedRectangle(cornerRadius: ALDSpacing.cornerRadiusSmall)
                                            .stroke(
                                                mood == option.emoji ? ALDColors.diaryAccent : .clear,
                                                lineWidth: 1.5
                                            )
                                    }
                            }
                            .accessibilityLabel(option.label)
                            .accessibilityAddTraits(mood == option.emoji ? .isSelected : [])
                        }
                    }
                }
            }

            TextEditor(text: $content)
                .font(ALDFonts.diaryContent)
                .foregroundStyle(ALDColors.diaryInk)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 180)
                .focused(isContentFocused)
                .accessibilityLabel("일기 내용")
        }
        .padding(ALDSpacing.lg)
        .background(ALDColors.diarySurface, in: RoundedRectangle(cornerRadius: ALDSpacing.cornerRadiusLarge))
        .overlay {
            RoundedRectangle(cornerRadius: ALDSpacing.cornerRadiusLarge)
                .stroke(.white.opacity(0.85), lineWidth: 1)
        }
        .shadow(color: ALDColors.diaryInk.opacity(0.08), radius: 16, y: 8)
        .sheet(isPresented: $isShowingDatePicker) {
            DiaryDatePickerSheet(date: $date)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }
}

/// 일기에 기록할 감정 선택 항목입니다.
private struct MoodOption: Identifiable {
    let emoji: String
    let label: String

    var id: String { emoji }
}

/// 한국어 날짜를 선택하는 테마형 시트입니다.
private struct DiaryDatePickerSheet: View {
    @Binding var date: Date
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: ALDSpacing.lg) {
            HStack {
                Text("날짜 선택")
                    .font(ALDFonts.title3)
                    .foregroundStyle(ALDColors.diaryInk)
                Spacer()
                Button("완료") { dismiss() }
                    .font(ALDFonts.buttonSmall)
                    .foregroundStyle(ALDColors.diaryAccent)
            }

            DatePicker("날짜", selection: $date, displayedComponents: [.date])
                .datePickerStyle(.graphical)
                .tint(ALDColors.diaryAccent)
                .environment(\.locale, Locale(identifier: "ko_KR"))
                .labelsHidden()

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding(.horizontal, ALDSpacing.lg)
        .padding(.top, ALDSpacing.xl)
        .padding(.bottom, ALDSpacing.lg)
        .background(ALDColors.diaryCanvas)
    }
}

/// 사진 추가와 사진별 캡션 입력을 제공하는 섹션입니다.
private struct DiaryEditorPhotoSection: View {
    let photos: [Photo]
    @Binding var selectedPhotoItems: [PhotosPickerItem]
    let isImportingPhotos: Bool
    let onCaptionChange: (Photo.ID, String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: ALDSpacing.xs) {
            HStack(spacing: ALDSpacing.sm) {
                Text("사진")
                    .font(ALDFonts.title3)
                    .foregroundStyle(ALDColors.diaryInk)
                PhotosPicker(
                    selection: $selectedPhotoItems,
                    maxSelectionCount: 10,
                    matching: .images
                ) {
                    Image.icon(ALDIcons.photoAdd)
                        .font(.system(size: ALDSpacing.iconSmall, weight: .semibold))
                        .frame(width: 36, height: 36)
                        .background(ALDColors.diaryInk, in: Capsule())
                        .foregroundStyle(.white)
                }
                .accessibilityLabel("사진 추가")
                .disabled(isImportingPhotos)
            }

            if isImportingPhotos {
                ProgressView("사진을 불러오는 중")
                    .font(ALDFonts.caption1)
                    .foregroundStyle(ALDColors.diaryInk)
            }

            if !photos.isEmpty {
                VStack(spacing: ALDSpacing.sm) {
                    ForEach(photos) { photo in
                        PhotoCaptionCard(
                            image: photo.imageData.flatMap(UIImage.init(data:)),
                            caption: photo.caption,
                            onCaptionChange: { onCaptionChange(photo.id, $0) }
                        )
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview("새 일기") {
    NavigationStack {
        DiaryEditorView(feature: DiaryEditorFeature(
            mode: .create,
            diaryRepository: MockDiaryRepository(),
            onSaved: { _ in },
            onCancelled: {}
        ))
    }
}

#Preview("일기 수정") {
    NavigationStack {
        DiaryEditorView(feature: DiaryEditorFeature(
            mode: .edit(PreviewDiaryData.diary),
            diaryRepository: MockDiaryRepository(),
            onSaved: { _ in },
            onCancelled: {}
        ))
    }
}
