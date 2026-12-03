import SwiftUI
import UIKit

/// Shared visual language for ULTRA-SAP.
/// Adaptive colors, Dynamic Type, spacing, radii, motion, and haptics.
/// List rows should use solid fills. Materials belong on single chrome surfaces, not cells.
enum UltraPalette {
    static let accent = adaptive(light: 0x0B6E56, dark: 0x3DDC97)
    static let accentDeep = adaptive(light: 0x085544, dark: 0x14956A)
    static let canvas = adaptive(light: 0xF3F1EC, dark: 0x0C1210)
    static let surface = adaptive(light: 0xFFFDFB, dark: 0x151C19)
    static let surfaceRaised = adaptive(light: 0xFFFFFF, dark: 0x1C2622)
    static let fill = adaptive(light: 0xE7E3DB, dark: 0x24302B)
    static let ink = adaptive(light: 0x17211C, dark: 0xF4F7F5)
    static let secondary = adaptive(light: 0x5C675F, dark: 0xA7B2AB)
    static let muted = adaptive(light: 0x7A847C, dark: 0x8B9690)
    static let hairline = adaptive(light: 0xDDD8CF, dark: 0x2C3833)
    static let incoming = surfaceRaised
    static let outgoing = adaptive(light: 0xDDF3E4, dark: 0x12493C)
    static let outgoingInk = adaptive(light: 0x10241C, dark: 0xF4FBF7)
    static let readReceipt = adaptive(light: 0x1D6FD0, dark: 0x7CC4FF)
    static let warning = adaptive(light: 0x9A6200, dark: 0xF0B429)
    static let danger = adaptive(light: 0xC23B3B, dark: 0xFF8A80)
    static let unreadWash = adaptive(light: 0xF4FBF7, dark: 0x12201B)
    static let pin = adaptive(light: 0x0B6E56, dark: 0x3DDC97)
    static let archive = adaptive(light: 0xC47B2B, dark: 0xE7A35A)
    static let mute = adaptive(light: 0x4C5D8A, dark: 0xA9B8DE)

    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            uiColor(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    private static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 255) / 255,
            green: CGFloat((hex >> 8) & 255) / 255,
            blue: CGFloat(hex & 255) / 255,
            alpha: 1
        )
    }
}

enum UltraType {
    static let name = Font.body.weight(.semibold)
    static let nameUnread = Font.body.weight(.bold)
    static let preview = Font.subheadline
    static let time = Font.caption.weight(.medium)
    static let meta = Font.caption2.weight(.medium)
    static let bubble = Font.body
    static let section = Font.title3.weight(.semibold)
    static let chip = Font.subheadline.weight(.semibold)
}

enum UltraSpace {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 24
}

enum UltraRadius {
    static let hairline: CGFloat = 8
    static let chip: CGFloat = 12
    static let control: CGFloat = 14
    static let bubble: CGFloat = 18
    static let bubbleTail: CGFloat = 5
    static let bubbleJoin: CGFloat = 7
    static let card: CGFloat = 20
    static let composer: CGFloat = 22
}

enum UltraMotion {
    static let snap = Animation.spring(response: 0.28, dampingFraction: 0.86)
    static let gentle = Animation.spring(response: 0.38, dampingFraction: 0.9)
    static let quick = Animation.easeOut(duration: 0.18)
}

enum UltraHaptic {
    static func selection() { Haptics.selection() }
    static func light() { AppHaptics.light() }
    static func success() { Haptics.success() }
    static func warning() { Haptics.error() }
}

enum InboxPreviewSymbol {
    /// Icon for a last-message preview when the text is a known media label.
    /// Ordinary sentences stay icon-free.
    static func systemImage(for preview: String) -> String? {
        let trimmed = preview.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let folded = trimmed.lowercased()
        let table: [(String, [String])] = [
            ("waveform", ["🎤", "voice message", "voice", "הודעה קולית", "הודעת קול", "הקלטה"]),
            ("video", ["🎥", "video", "סרטון", "וידאו"]),
            ("photo", ["📷", "🖼", "photo", "image", "תמונה"]),
            ("doc.fill", ["📄", "document", "מסמך", "קובץ"]),
            ("music.note", ["audio", "שמע"]),
            ("location.fill", ["📍", "location", "מיקום"]),
            ("person.crop.circle", ["👤", "contact", "איש קשר"]),
            ("face.smiling", ["sticker", "מדבקה"]),
            ("viewfinder", ["view once", "צפייה חד פעמית", "צפייה חד-פעמית"])
        ]
        for (icon, keys) in table {
            for key in keys {
                let foldedKey = key.lowercased()
                if trimmed.hasPrefix(key) || matches(folded, key: foldedKey) {
                    return icon
                }
            }
        }
        return nil
    }

    private static func matches(_ value: String, key: String) -> Bool {
        if value == key { return true }
        let separators = [" ", ":", "·", "-", "—"]
        return separators.contains { value.hasPrefix(key + $0) }
    }
}

struct InboxSkeletonRow: View {
    var body: some View {
        HStack(spacing: UltraSpace.sm) {
            Circle()
                .fill(UltraPalette.fill)
                .frame(width: 54, height: 54)
            VStack(alignment: .leading, spacing: UltraSpace.xs) {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(UltraPalette.fill)
                    .frame(width: 148, height: 12)
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(UltraPalette.fill.opacity(0.75))
                    .frame(height: 10)
                    .frame(maxWidth: 220)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, UltraSpace.xs)
        .accessibilityHidden(true)
    }
}

struct InboxEmptyState: View {
    let title: String
    var subtitle: String = ""
    var systemImage: String = "bubble.left.and.bubble.right"

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(UltraPalette.accent)
                .frame(width: 68, height: 68)
                .background(UltraPalette.accent.opacity(0.12), in: Circle())
            Text(title)
                .font(UltraType.section)
                .multilineTextAlignment(.center)
            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(UltraType.preview)
                    .foregroundStyle(UltraPalette.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, UltraSpace.xl)
        .padding(.vertical, UltraSpace.lg)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
