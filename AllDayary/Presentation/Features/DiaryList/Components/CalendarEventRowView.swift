import SwiftUI

/// 기기 캘린더 일정 아이템 뷰입니다.
struct CalendarEventRowView: View {
    let event: CalendarEvent

    var body: some View {
        HStack(spacing: ALDSpacing.md) {
            Image.icon(ALDIcons.calendar)
                .font(.system(size: ALDSpacing.icon))
                .foregroundStyle(ALDColors.secondary)
                .frame(width: ALDSpacing.photoThumbnail, height: ALDSpacing.photoThumbnail)
                .background(ALDColors.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: ALDSpacing.cornerRadiusSmall))

            VStack(alignment: .leading, spacing: ALDSpacing.xs) {
                Text(event.startDate.formatted(style: event.isAllDay ? .medium : .dateTime))
                    .font(ALDFonts.caption1)
                    .foregroundStyle(ALDColors.diaryInk.opacity(0.65))

                Text(event.title)
                    .font(ALDFonts.body)
                    .foregroundStyle(ALDColors.diaryInk)
                    .lineLimit(2)

                Text(event.calendarName)
                    .font(ALDFonts.caption2)
                    .foregroundStyle(ALDColors.secondary)
            }

            Spacer()
        }
        .padding(ALDSpacing.md)
        .background(ALDColors.diarySurface, in: RoundedRectangle(cornerRadius: ALDSpacing.cardCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: ALDSpacing.cardCornerRadius)
                .stroke(.white.opacity(0.85), lineWidth: 1)
        }
        .shadow(color: ALDColors.diaryInk.opacity(0.06), radius: 10, y: 5)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("캘린더 일정, \(event.title)")
    }
}
