import SwiftUI

/// 일기 목록 화면입니다.
struct DiaryListView: View {
    @Bindable var feature: DiaryListFeature
    @State private var diaryPendingDeletion: Diary?

    var body: some View {
        NavigationStack {
            ZStack {
                ALDColors.diaryCanvas.ignoresSafeArea()

                if feature.diaries.isEmpty && feature.calendarEvents.isEmpty && !feature.isLoading {
                    EmptyStateView.noDiaries { feature.createDiary() }
                } else {
                    diaryList
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(ALDColors.diaryCanvas, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { feature.showCalendarSettings() } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: ALDSpacing.iconSmall, weight: .semibold))
                            .frame(width: 34, height: 34)
                            .foregroundStyle(ALDColors.diaryInk)
                    }
                    .accessibilityLabel("캘린더 설정")
                }

                ToolbarItem(placement: .principal) {
                    Label("AllDayary", systemImage: "leaf.fill")
                        .font(.system(size: 22, weight: .semibold, design: .serif))
                        .foregroundStyle(ALDColors.diaryInk)
                        .labelStyle(.titleAndIcon)
                        .accessibilityLabel("AllDayary")
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: ALDSpacing.xxs) {
                        Button { feature.createCalendarEvent() } label: {
                            Image.icon(ALDIcons.calendar)
                                .font(.system(size: ALDSpacing.iconSmall, weight: .bold))
                                .frame(width: 34, height: 34)
                                .background(ALDColors.diaryAccent, in: Circle())
                                .foregroundStyle(.white)
                        }
                        .accessibilityLabel("캘린더 일정 추가")

                        Button { feature.createDiary() } label: {
                            Image.icon(ALDIcons.add)
                                .font(.system(size: ALDSpacing.iconSmall, weight: .bold))
                                .frame(width: 34, height: 34)
                                .background(ALDColors.diaryAccent, in: Circle())
                                .foregroundStyle(.white)
                        }
                        .accessibilityLabel("일기 작성")
                    }
                }
            }
            .loadingOverlay(isLoading: feature.isLoading)
            .task { feature.loadDiaries() }
            .alert("오류", isPresented: Binding(
                get: { feature.error != nil },
                set: { if !$0 { feature.error = nil } }
            )) {
                Button("확인", role: .cancel) { feature.error = nil }
            } message: {
                Text(feature.error ?? "")
            }
            .alert("일기를 삭제할까요?", isPresented: Binding(
                get: { diaryPendingDeletion != nil },
                set: { if !$0 { diaryPendingDeletion = nil } }
            )) {
                Button("삭제", role: .destructive) {
                    guard let diary = diaryPendingDeletion else { return }
                    feature.deleteDiary(id: diary.id)
                    diaryPendingDeletion = nil
                }
                Button("취소", role: .cancel) { diaryPendingDeletion = nil }
            } message: {
                Text("삭제한 일기와 첨부 사진은 복구할 수 없습니다.")
            }
            .sheet(item: $feature.destination) { destination in
                switch destination {
                case let .editor(editor):
                    NavigationStack { DiaryEditorView(feature: editor) }
                case let .calendarEventEditor(editor):
                    CalendarEventEditorView(feature: editor)
                case let .calendarSettings(settings):
                    CalendarSettingsView(feature: settings)
                }
            }
        }
    }

    private var diaryList: some View {
        ScrollView {
            LazyVStack(spacing: ALDSpacing.sm) {
                ForEach(items) { item in
                    switch item {
                    case let .diary(diary):
                        DiaryRowView(diary: diary)
                            .onTapGesture { feature.editDiary(diary) }
                            .contextMenu {
                                Button(role: .destructive) {
                                    diaryPendingDeletion = diary
                                } label: {
                                    Label("삭제", systemImage: ALDIcons.delete)
                                }
                            }
                    case let .calendarEvent(event):
                        CalendarEventRowView(event: event)
                    }
                }
            }
            .padding(ALDSpacing.screenPadding)
        }
        .background(ALDColors.diaryCanvas)
    }

    private var items: [DiaryListItem] {
        (feature.diaries.map(DiaryListItem.diary) + feature.calendarEvents.map(DiaryListItem.calendarEvent))
            .sorted { $0.date > $1.date }
    }
}

private enum DiaryListItem: Identifiable {
    case diary(Diary)
    case calendarEvent(CalendarEvent)

    var id: String {
        switch self {
        case let .diary(diary): "diary-\(diary.id.uuidString)"
        case let .calendarEvent(event): "event-\(event.id)"
        }
    }

    var date: Date {
        switch self {
        case let .diary(diary): diary.date
        case let .calendarEvent(event): event.startDate
        }
    }
}

#Preview("빈 목록") {
    DiaryListView(feature: DiaryListFeature(diaryRepository: MockDiaryRepository()))
}

#Preview("일기가 있는 목록") {
    let feature = DiaryListFeature(diaryRepository: MockDiaryRepository())
    feature.diaries = PreviewDiaryData.diaries
    return DiaryListView(feature: feature)
}
