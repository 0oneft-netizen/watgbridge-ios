import SwiftUI
import UIKit

// Visual tokens. Names stay so existing call sites keep compiling.
enum WhatsAppVisualDesign {
    static let brand = UltraPalette.accentDeep
    static let accent = UltraPalette.accent
    static let background = UltraPalette.canvas
    static let surface = UltraPalette.surface
    static let primaryText = UltraPalette.ink
    static let secondaryText = UltraPalette.secondary
    static let mutedText = UltraPalette.muted
    static let border = UltraPalette.hairline
    static let incoming = UltraPalette.incoming
    static let outgoing = UltraPalette.outgoing
    static let outgoingText = UltraPalette.outgoingInk
    static let bubbleRadius = UltraRadius.bubble

    static func bubbleShape(
        fromMe: Bool,
        beginsGroup: Bool = true,
        endsGroup: Bool = true
    ) -> UnevenRoundedRectangle {
        let full = UltraRadius.bubble
        let join = UltraRadius.bubbleJoin
        let tail = UltraRadius.bubbleTail
        return UnevenRoundedRectangle(
            topLeadingRadius: beginsGroup ? full : join,
            bottomLeadingRadius: endsGroup ? (fromMe ? full : tail) : join,
            bottomTrailingRadius: endsGroup ? (fromMe ? tail : full) : join,
            topTrailingRadius: beginsGroup ? full : join
        )
    }
}

struct WhatsAppListStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background(WhatsAppVisualDesign.background)
            .listRowBackground(WhatsAppVisualDesign.surface)
            .tint(WhatsAppVisualDesign.accent)
            .toolbarBackground(WhatsAppVisualDesign.surface, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }
}
