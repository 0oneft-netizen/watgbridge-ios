import SwiftUI

struct SmartJumpToLatestButton: View {
    let unseen: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .top) {
                Image(systemName: "chevron.down")
                    .font(.body.weight(.bold))
                    .foregroundStyle(UltraPalette.accent)
                    .frame(width: 42, height: 42)
                    .background(UltraPalette.surface, in: Circle())
                    .overlay {
                        Circle().stroke(UltraPalette.hairline, lineWidth: 0.6)
                    }
                    .shadow(color: .black.opacity(0.12), radius: 6, y: 2)

                if unseen > 0 {
                    Text(unseen > 99 ? "99+" : "\(unseen)")
                        .font(.caption2.bold())
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 6)
                        .frame(minWidth: 20, minHeight: 20)
                        .background(UltraPalette.accentDeep, in: Capsule())
                        .offset(y: -8)
                }
            }
            .padding(.top, unseen > 0 ? 8 : 0)
        }
        .buttonStyle(.plain)
        .scaleEffect(unseen > 0 ? 1.06 : 1)
        .animation(UltraMotion.snap, value: unseen)
        .accessibilityLabel(unseen > 0 ? "\(unseen) הודעות חדשות, גלילה לסוף" : "גלילה לסוף")
    }
}
