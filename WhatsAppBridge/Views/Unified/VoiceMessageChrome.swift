import SwiftUI

struct VoiceMessageChrome: View {
    let isPlaying: Bool
    let progress: Double
    let durationText: String
    let action: () -> Void

    private static let bars: [CGFloat] = [
        0.35, 0.62, 0.88, 0.48, 1, 0.7, 0.42, 0.9,
        0.55, 0.78, 0.36, 0.96, 0.6, 0.44, 0.82, 0.5
    ]

    private var safeProgress: Double {
        min(max(progress, 0), 1)
    }

    var body: some View {
        HStack(spacing: 10) {
            Button(action: action) {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.white)
                    .frame(width: 36, height: 36)
                    .background(UltraPalette.accentDeep, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isPlaying ? "השהיית הקלטה" : "השמעת הקלטה")

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .center, spacing: 2) {
                    ForEach(Array(Self.bars.enumerated()), id: \.offset) { index, height in
                        let played = Double(index) / Double(Self.bars.count) < safeProgress
                        Capsule()
                            .fill(played ? UltraPalette.accent : UltraPalette.muted.opacity(0.45))
                            .frame(width: 3, height: max(CGFloat(4), height * CGFloat(20)))
                    }
                }
                .frame(height: 22)
                .accessibilityHidden(true)

                Text(durationText)
                    .font(UltraType.meta)
                    .monospacedDigit()
                    .foregroundStyle(UltraPalette.secondary)
            }
        }
        .frame(minWidth: 196, alignment: .leading)
        .padding(.vertical, 2)
    }
}
