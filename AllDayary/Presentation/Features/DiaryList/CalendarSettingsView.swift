import Observation
import SwiftUI

/// 목록에 표시할 기기 캘린더를 선택하는 설정 화면입니다.
struct CalendarSettingsView: View {
    @Bindable var feature: CalendarSettingsFeature
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("캘린더 일정 표시", isOn: Binding(
                        get: { feature.isCalendarVisible },
                        set: { feature.setCalendarVisible($0) }
                    ))

                    Picker("앞으로 표시할 기간", selection: Binding(
                        get: { feature.futureCalendarDays },
                        set: { feature.setFutureCalendarDays($0) }
                    )) {
                        Text("7일").tag(7)
                        Text("30일").tag(30)
                        Text("90일").tag(90)
                        Text("180일").tag(180)
                        Text("1년").tag(365)
                    }
                } header: {
                    Text("표시 범위")
                } footer: {
                    Text("선택한 기간 안의 미래 일정만 일기 목록에 표시됩니다.")
                }

                Section {
                    if feature.calendars.isEmpty && !feature.isLoading {
                        Text("표시할 캘린더가 없습니다.")
                            .foregroundStyle(ALDColors.textSecondary)
                    } else {
                        ForEach(feature.calendars) { calendar in
                            Toggle(calendar.title, isOn: Binding(
                                get: { feature.selectedCalendarIDs.contains(calendar.id) },
                                set: { feature.setCalendar(calendar.id, isSelected: $0) }
                            ))
                        }
                    }
                } header: {
                    Text("노출할 캘린더")
                } footer: {
                    Text("선택한 캘린더의 일정만 일기 목록에 함께 표시됩니다.")
                }
                .disabled(!feature.isCalendarVisible)
            }
            .navigationTitle("캘린더 설정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("완료") { dismiss() }
                }
            }
            .task { feature.loadCalendars() }
            .onDisappear { feature.finish() }
            .loadingOverlay(isLoading: feature.isLoading)
            .alert("오류", isPresented: Binding(
                get: { feature.error != nil },
                set: { if !$0 { feature.error = nil } }
            )) {
                Button("확인", role: .cancel) { feature.error = nil }
            } message: {
                Text(feature.error ?? "")
            }
        }
    }
}

@MainActor
@Observable
final class CalendarSettingsFeature: Identifiable {
    let id = UUID()
    var calendars: [DeviceCalendar] = []
    var selectedCalendarIDs = Set<String>()
    var isCalendarVisible = true
    var futureCalendarDays = 180
    var isLoading = false
    var error: String?

    private let calendarEventRepository: any CalendarEventRepositoryProtocol
    private let calendarSelectionStore: any CalendarSelectionStoreProtocol
    private let onFinished: () -> Void

    init(
        calendarEventRepository: any CalendarEventRepositoryProtocol,
        calendarSelectionStore: any CalendarSelectionStoreProtocol,
        onFinished: @escaping () -> Void = {}
    ) {
        self.calendarEventRepository = calendarEventRepository
        self.calendarSelectionStore = calendarSelectionStore
        self.onFinished = onFinished
    }

    func loadCalendars() {
        guard !isLoading else { return }
        isLoading = true

        Task {
            do {
                isCalendarVisible = calendarSelectionStore.isCalendarVisible()
                futureCalendarDays = calendarSelectionStore.futureCalendarDays()
                calendars = try await calendarEventRepository.fetchCalendars()
                selectedCalendarIDs = calendarSelectionStore.selectedCalendarIDs() ?? Set(calendars.map(\.id))
                isLoading = false
            } catch {
                isLoading = false
                self.error = error.localizedDescription
            }
        }
    }

    func setCalendar(_ calendarID: String, isSelected: Bool) {
        if isSelected {
            selectedCalendarIDs.insert(calendarID)
        } else {
            selectedCalendarIDs.remove(calendarID)
        }
        calendarSelectionStore.saveSelectedCalendarIDs(selectedCalendarIDs)
    }

    func setCalendarVisible(_ isVisible: Bool) {
        isCalendarVisible = isVisible
        calendarSelectionStore.saveCalendarVisible(isVisible)
    }

    func setFutureCalendarDays(_ days: Int) {
        futureCalendarDays = days
        calendarSelectionStore.saveFutureCalendarDays(days)
    }

    func finish() {
        onFinished()
    }
}
