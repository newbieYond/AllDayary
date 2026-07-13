import SwiftUI

/// 일기 목록 화면입니다.
struct DiaryListView: View {
    @Bindable var feature: DiaryListFeature
    @State private var diaryPendingDeletion: Diary?

    var body: some View {
        NavigationStack {
            ZStack {
                ALDColors.diaryCanvas.ignoresSafeArea()

                if feature.diaries.isEmpty && !feature.isLoading {
                    EmptyStateView.noDiaries { feature.createDiary() }
                } else {
                    diaryList
                }
            }
            .navigationTitle("AllDayary")
            .toolbarBackground(ALDColors.diaryCanvas, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { feature.createDiary() } label: {
                        Image.icon(ALDIcons.add)
                            .font(.system(size: ALDSpacing.iconSmall, weight: .bold))
                            .frame(width: 36, height: 36)
                            .background(ALDColors.diaryAccent, in: Circle())
                            .foregroundStyle(.white)
                    }
                    .accessibilityLabel("일기 작성")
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
                }
            }
        }
    }

    private var diaryList: some View {
        ScrollView {
            LazyVStack(spacing: ALDSpacing.sm) {
                ForEach(feature.diaries) { diary in
                    DiaryRowView(diary: diary)
                        .onTapGesture { feature.editDiary(diary) }
                        .contextMenu {
                            Button(role: .destructive) {
                                diaryPendingDeletion = diary
                            } label: {
                                Label("삭제", systemImage: ALDIcons.delete)
                            }
                        }
                }
            }
            .padding(ALDSpacing.screenPadding)
        }
        .background(ALDColors.diaryCanvas)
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
