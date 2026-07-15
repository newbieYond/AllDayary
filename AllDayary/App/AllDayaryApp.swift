import SwiftData
import SwiftUI

@main
struct AllDayaryApp: App {
    let container: ModelContainer
    @State private var rootFeature: RootFeature

    init() {
        do {
            container = try ModelContainer(
                for: DiaryEntity.self, PhotoEntity.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: false)
            )
        } catch {
            fatalError("SwiftData 컨테이너를 초기화할 수 없습니다: \(error)")
        }

        let swiftDataManager = SwiftDataManager(modelContext: container.mainContext)
        let diaryRepository = DiaryRepository(
            swiftDataManager: swiftDataManager,
            fileStorageManager: FileStorageManager()
        )
        _rootFeature = State(initialValue: RootFeature(
            diaryRepository: diaryRepository,
            calendarEventRepository: EventKitCalendarEventRepository(),
            calendarSelectionStore: UserDefaultsCalendarSelectionStore()
        ))
    }

    var body: some Scene {
        WindowGroup {
            RootView(feature: rootFeature)
                .modelContainer(container)
        }
    }
}
