import SwiftUI

enum ConversationDesign {
    static let bubbleRadius = UltraRadius.bubble
    static let bubbleTailRadius = UltraRadius.bubbleTail
    static let messageSpacing: CGFloat = 2
    static let groupSpacing = UltraSpace.xs
    static let horizontalInset: CGFloat = 0
    static let bubbleHorizontalPadding: CGFloat = 11
    static let bubbleVerticalPadding: CGFloat = 7
    static let maximumBubbleWidth = AppVisualDesign.bubbleMaximumWidth

    static func bubbleColor(fromMe: Bool) -> Color {
        fromMe ? UltraPalette.outgoing : UltraPalette.incoming
    }
}
