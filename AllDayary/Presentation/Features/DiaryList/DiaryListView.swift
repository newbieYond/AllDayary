import SwiftUI

/// 일기 목록 화면입니다.
struct DiaryListView: View {
    @Bindable var feature: DiaryListFeature

    var body: some View {
        NavigationStack {
            ZStack {
                if feature.diaries.isEmpty && !feature.isLoading {
                    EmptyStateView.noDiaries { feature.createDiary() }
                } else {
                    diaryList
                }
            }
            .navigationTitle("AllDayary")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { feature.createDiary() } label: {
                        Image.icon(ALDIcons.add)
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
            .sheet(item: $feature.destination) { destination in
                switch destination {
                case let .editor(editor):
                    NavigationStack { DiaryEditorView(feature: editor) }
                case let .detail(detail):
                    NavigationStack { DiaryDetailView(feature: detail) }
                }
            }
        }
    }

    private var diaryList: some View {
        ScrollView {
            LazyVStack(spacing: ALDSpacing.sm) {
                ForEach(feature.diaries) { diary in
                    DiaryRowView(diary: diary)
                        .onTapGesture { feature.showDiary(diary) }
                        .contextMenu {
                            Button(role: .destructive) {
                                feature.deleteDiary(id: diary.id)
                            } label: {
                                Label("삭제", systemImage: ALDIcons.delete)
                            }
                        }
                }
            }
            .padding(ALDSpacing.screenPadding)
        }
        .background(ALDColors.background)
    }
}

#Preview("빈 목록") {
    DiaryListView(feature: DiaryListFeature(diaryRepository: MockDiaryRepository()))
}

#Preview("일기가 있는 목록") {
    let feature = DiaryListFeature(diaryRepository: MockDiaryRepository())
    feature.diaries = [
        Diary(date: .now, content: "오늘은 산책하며 여유로운 시간을 보냈다."),
        Diary(date: .now.addingTimeInterval(-86_400), content: "AllDayary 화면을 다듬었다.")
    ]
    return DiaryListView(feature: feature)
}
