import SwiftUI

struct ChatDateChip: View {
    let timestamp: Int64

    private var date: Date {
        let raw = timestamp > 10_000_000_000 ? timestamp / 1000 : timestamp
        return Date(timeIntervalSince1970: TimeInterval(raw))
    }

    private var text: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "היום"
        }
        if calendar.isDateInYesterday(date) {
            return "אתמול"
        }
        return date.formatted(date: .abbreviated, time: .omitted)
    }

    var body: some View {
        Text(text)
            .font(UltraType.meta)
            .foregroundStyle(UltraPalette.secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(UltraPalette.surface.opacity(0.94), in: Capsule())
            .overlay {
                Capsule().stroke(UltraPalette.hairline, lineWidth: 0.5)
            }
            .padding(.vertical, 8)
            .accessibilityAddTraits(.isHeader)
    }
}
