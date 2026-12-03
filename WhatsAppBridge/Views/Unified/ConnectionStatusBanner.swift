import SwiftUI

struct ConnectionStatusBanner: View {
    let connected: Bool
    let text: String?

    var body: some View {
        if !connected {
            HStack(spacing: 8) {
                Image(systemName: "wifi.slash")
                Text(text ?? "אין חיבור")
                    .font(UltraType.meta)
                Spacer(minLength: 0)
            }
            .foregroundStyle(UltraPalette.warning)
            .padding(.horizontal, 14)
            .frame(height: 36)
            .background(UltraPalette.warning.opacity(0.14))
            .accessibilityElement(children: .combine)
        }
    }
}
