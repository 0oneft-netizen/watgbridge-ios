import SwiftUI

struct ChatDateChip: View {
    let timestamp: Int64

    var body: some View {
        Text(UltraClock.dayLabel(from: timestamp))
            .font(.caption2.weight(.semibold))
            .foregroundStyle(UltraPalette.ink.opacity(0.8))
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(UltraPalette.surface.opacity(0.92), in: Capsule())
            .shadow(color: .black.opacity(0.05), radius: 1, y: 1)
            .padding(.vertical, 8)
            .accessibilityAddTraits(.isHeader)
    }
}

struct UnreadSeparatorPill: View {
    var body: some View {
        Text("הודעות שלא נקראו")
            .font(.caption2.weight(.bold))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(UltraPalette.badgeGreen, in: Capsule())
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .accessibilityAddTraits(.isHeader)
    }
}
