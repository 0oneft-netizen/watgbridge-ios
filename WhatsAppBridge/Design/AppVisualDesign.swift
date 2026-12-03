import SwiftUI
import UIKit

enum AppVisualDesign {
    static let accent = UltraPalette.accent
    static let outgoingBubble = UltraPalette.outgoing
    static let incomingBubble = UltraPalette.incoming
    static let screenBackground = UltraPalette.canvas
    static let chatBackgroundLight = UltraPalette.canvas
    static let chatBackgroundDark = UltraPalette.canvas
    static let composerBackground = UltraPalette.surface
    static let composerField = UltraPalette.canvas
    static let separator = UltraPalette.hairline
    static let avatarFill = UltraPalette.fill
    static let outgoingText = UltraPalette.outgoingInk
    static let outgoingMetadata = UltraPalette.secondary

    static let bubbleRadius = UltraRadius.bubble
    static let bubbleMaximumWidth: CGFloat = 320
    static let avatarSize: CGFloat = 54
    static let chatAvatarSize: CGFloat = 36
    static let rowVerticalPadding: CGFloat = 8
    static let screenHorizontalPadding = UltraSpace.md
}

struct AppAvatarPlaceholder: View {
    let initials: String
    var size: CGFloat = AppVisualDesign.avatarSize

    var body: some View {
        ZStack {
            Circle()
                .fill(AppVisualDesign.avatarFill)
            if initials.isEmpty {
                Image(systemName: "person.fill")
                    .font(.system(size: size * 0.42, weight: .medium))
                    .foregroundStyle(UltraPalette.accent.opacity(0.8))
            } else {
                Text(initials)
                    .font(.system(size: max(12, size * 0.34), weight: .bold))
                    .foregroundStyle(UltraPalette.accent)
                    .minimumScaleFactor(0.6)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

struct SessionMiniBadge: View {
    let name: String

    var body: some View {
        if !name.isEmpty {
            HStack(spacing: 4) {
                Circle()
                    .fill(UltraPalette.accent)
                    .frame(width: 6, height: 6)
                Text(name)
                    .font(UltraType.meta)
                    .lineLimit(1)
            }
            .foregroundStyle(UltraPalette.secondary)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(UltraPalette.fill, in: Capsule())
            .accessibilityLabel(name)
        }
    }
}
