import SwiftUI
import SwiftData
import ComposableArchitecture

@main
struct AllDayaryApp: App {
    // SwiftData ModelContainer
    let container: ModelContainer

    // TCA Store
    let store: StoreOf<RootFeature>

    init() {
        // SwiftData 컨테이너 초기화
        do {
            container = try ModelContainer(
                for: DiaryEntity.self, PhotoEntity.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: false)
            )
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }

        // TCA Store 초기화
        store = Store(initialState: RootFeature.State()) {
            RootFeature()
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView(store: store)
                .modelContainer(container)
        }
    }
}
