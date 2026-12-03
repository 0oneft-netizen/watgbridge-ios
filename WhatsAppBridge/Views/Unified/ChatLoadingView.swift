import SwiftUI

struct ChatLoadingView: View {
    var body: some View {
        VStack(spacing: 14) {
            Spacer()
            VStack(spacing: 8) {
                ForEach(0..<5, id: \.self) { index in
                    loadingBubble(outgoing: index.isMultiple(of: 2))
                }
            }
            .environment(\.layoutDirection, .leftToRight)
            .accessibilityHidden(true)
            ProgressView()
            Text("טוען הודעות…")
                .font(UltraType.meta)
                .foregroundStyle(UltraPalette.muted)
            Spacer()
        }
        .padding(.horizontal, UltraSpace.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func loadingBubble(outgoing: Bool) -> some View {
        HStack {
            if outgoing { Spacer(minLength: 72) }
            RoundedRectangle(cornerRadius: UltraRadius.bubble, style: .continuous)
                .fill(outgoing ? UltraPalette.outgoing : UltraPalette.incoming)
                .frame(width: outgoing ? 168 : 204, height: 44)
                .overlay {
                    RoundedRectangle(cornerRadius: UltraRadius.bubble, style: .continuous)
                        .stroke(UltraPalette.hairline.opacity(0.7), lineWidth: 0.5)
                }
            if !outgoing { Spacer(minLength: 72) }
        }
    }
}
