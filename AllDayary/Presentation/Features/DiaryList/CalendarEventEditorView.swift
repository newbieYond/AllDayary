import SwiftUI
import UIKit

/// 기기 캘린더에 새 일정을 저장하는 화면입니다.
struct CalendarEventEditorView: View {
    @Bindable var feature: CalendarEventEditorFeature
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            Form {
                Section("일정") {
                    TextField("제목", text: $feature.title)
                    Toggle("종일", isOn: $feature.isAllDay)
                    DatePicker("시작", selection: $feature.startDate, displayedComponents: feature.isAllDay ? .date : [.date, .hourAndMinute])
                    DatePicker("종료", selection: $feature.endDate, in: feature.startDate..., displayedComponents: feature.isAllDay ? .date : [.date, .hourAndMinute])
                }

                Section {
                    if feature.writableCalendars.isEmpty {
                        Text("새 일정을 추가할 수 있는 캘린더가 없습니다.")
                            .foregroundStyle(ALDColors.textSecondary)
                    } else {
                        Picker("저장할 캘린더", selection: $feature.selectedCalendarID) {
                            ForEach(feature.writableCalendars) { calendar in
                                Text(calendar.title).tag(Optional(calendar.id))
                            }
                        }
                    }
                } header: {
                    Text("캘린더")
                } footer: {
                    Text("기기 설정에서 동기화가 켜진 캘린더가 표시됩니다.")
                }
            }
            .navigationTitle("캘린더 일정 추가")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") { feature.save() }
                        .disabled(!feature.canSave || feature.isSaving)
                }
            }
            .task { feature.loadCalendars() }
            .alert("오류", isPresented: Binding(
                get: { feature.error != nil },
                set: { if !$0 { feature.error = nil } }
            )) {
                if feature.isCalendarAccessDenied {
                    Button("설정 열기") {
                        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                        openURL(url)
                    }
                }
                Button("확인", role: .cancel) { feature.error = nil }
            } message: {
                Text(feature.error ?? "")
            }
        }
    }
}

@MainActor
@Observable
final class CalendarEventEditorFeature {
    let id = UUID()
    var title = ""
    var startDate = Date()
    var endDate = Date().addingTimeInterval(3_600)
    var isAllDay = false
    var calendars: [DeviceCalendar] = []
    var selectedCalendarID: String?
    var isSaving = false
    var error: String?
    var isCalendarAccessDenied = false

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && selectedCalendarID != nil
    }

    var writableCalendars: [DeviceCalendar] {
        calendars.filter(\.canAddEvents)
    }

    private let calendarEventRepository: any CalendarEventRepositoryProtocol
    private let onSaved: () -> Void

    init(calendarEventRepository: any CalendarEventRepositoryProtocol, onSaved: @escaping () -> Void) {
        self.calendarEventRepository = calendarEventRepository
        self.onSaved = onSaved
    }

    func loadCalendars() {
        Task {
            do {
                isCalendarAccessDenied = false
                calendars = try await calendarEventRepository.fetchCalendars()
                selectedCalendarID = writableCalendars.first?.id
                if writableCalendars.isEmpty { error = CalendarEventError.noWritableCalendar.localizedDescription }
            } catch {
                handleCalendarError(error)
            }
        }
    }

    func save() {
        guard let selectedCalendarID, canSave else { return }
        isSaving = true
        Task {
            do {
                try await calendarEventRepository.saveEvent(title: title, startDate: startDate, endDate: endDate, isAllDay: isAllDay, calendarID: selectedCalendarID)
                isSaving = false
                onSaved()
            } catch {
                isSaving = false
                handleCalendarError(error)
            }
        }
    }

    private func handleCalendarError(_ error: Error) {
        isCalendarAccessDenied = (error as? CalendarEventError) == .accessDenied
        self.error = error.localizedDescription
    }
}
