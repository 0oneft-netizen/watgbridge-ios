import SwiftUI

struct EmptyConversationState: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "message.fill")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(UltraPalette.accent)
                .frame(width: 64, height: 64)
                .background(UltraPalette.accent.opacity(0.12), in: Circle())
            Text(title)
                .font(UltraType.section)
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(UltraType.preview)
                .foregroundStyle(UltraPalette.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(28)
        .frame(maxWidth: 360)
    }
}
