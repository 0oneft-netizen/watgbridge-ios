import SwiftUI
import UIKit

/// Shared visual language for ULTRA-SAP.
/// Adaptive colors, Dynamic Type, spacing, radii, motion, and haptics.
/// List rows should use solid fills. Materials belong on single chrome surfaces, not cells.
enum UltraPalette {
    // Layout colors follow the familiar messaging-app pattern. The product name stays ULTRA-SAP.
    static let accent = adaptive(light: 0x128C7E, dark: 0x25D366)
    static let accentDeep = adaptive(light: 0x075E54, dark: 0x0B6E56)
    static let badgeGreen = adaptive(light: 0x25D366, dark: 0x25D366)
    static let welcome = adaptive(light: 0x075E54, dark: 0x0B141A)
    static let canvas = adaptive(light: 0xFFFFFF, dark: 0x111B21)
    static let surface = adaptive(light: 0xFFFFFF, dark: 0x111B21)
    static let surfaceRaised = adaptive(light: 0xFFFFFF, dark: 0x202C33)
    static let fill = adaptive(light: 0xF0F2F5, dark: 0x202C33)
    static let ink = adaptive(light: 0x111B21, dark: 0xE9EDEF)
    static let secondary = adaptive(light: 0x667781, dark: 0x8696A0)
    static let muted = adaptive(light: 0x8696A0, dark: 0x8696A0)
    static let hairline = adaptive(light: 0xE9EDEF, dark: 0x2A3942)
    static let incoming = adaptive(light: 0xFFFFFF, dark: 0x202C33)
    static let outgoing = adaptive(light: 0xD9FDD3, dark: 0x005C4B)
    static let outgoingInk = adaptive(light: 0x111B21, dark: 0xE9EDEF)
    static let readReceipt = adaptive(light: 0x53BDEB, dark: 0x53BDEB)
    static let warning = adaptive(light: 0x9A6200, dark: 0xF0B429)
    static let danger = adaptive(light: 0xC23B3B, dark: 0xFF8A80)
    static let unreadWash = adaptive(light: 0xFFFFFF, dark: 0x111B21)
    static let chatCanvas = adaptive(light: 0xE5DDD5, dark: 0x0B141A)
    static let composerBar = adaptive(light: 0xF0F2F5, dark: 0x1F2C34)
    static let pin = adaptive(light: 0x128C7E, dark: 0x25D366)
    static let archive = adaptive(light: 0xC47B2B, dark: 0xE7A35A)
    static let mute = adaptive(light: 0x54656F, dark: 0x8696A0)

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

enum UltraClock {
    private static let time: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "he_IL")
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter
    }()
    private static let weekday: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "he_IL")
        formatter.setLocalizedDateFormatFromTemplate("EEE")
        return formatter
    }()
    private static let dayMonth: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "he_IL")
        formatter.setLocalizedDateFormatFromTemplate("ddMM")
        return formatter
    }()
    private static let dayChip: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "he_IL")
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    static func listStamp(from raw: Int64) -> String {
        guard raw > 0 else { return "" }
        var seconds = raw
        if seconds > 10_000_000_000 { seconds /= 1000 }
        let date = Date(timeIntervalSince1970: TimeInterval(seconds))
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return time.string(from: date) }
        if calendar.isDateInYesterday(date) { return "אתמול" }
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: Date())).day ?? 999
        if days < 7 { return weekday.string(from: date) }
        return dayMonth.string(from: date)
    }

    static func dayLabel(from raw: Int64) -> String {
        var seconds = raw
        if seconds > 10_000_000_000 { seconds /= 1000 }
        let date = Date(timeIntervalSince1970: TimeInterval(seconds))
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "היום" }
        if calendar.isDateInYesterday(date) { return "אתמול" }
        return dayChip.string(from: date)
    }

    static func bubbleTime(from raw: Int64) -> String {
        guard raw > 0 else { return "" }
        var seconds = raw
        if seconds > 10_000_000_000 { seconds /= 1000 }
        return time.string(from: Date(timeIntervalSince1970: TimeInterval(seconds)))
    }
}

struct WABubbleShape: Shape {
    var fromMe: Bool
    var endsGroup: Bool

    func path(in rect: CGRect) -> Path {
        let radius: CGFloat = 8
        let tail: CGFloat = endsGroup ? 6 : 0
        let bubble = fromMe
            ? rect.inset(by: UIEdgeInsets(top: 0, left: 0, bottom: 0, right: tail))
            : rect.inset(by: UIEdgeInsets(top: 0, left: tail, bottom: 0, right: 0))
        var path = Path(roundedRect: bubble, cornerRadius: radius)
        guard tail > 0 else { return path }
        if fromMe {
            path.move(to: CGPoint(x: bubble.maxX - 4, y: bubble.maxY - 12))
            path.addLine(to: CGPoint(x: rect.maxX, y: bubble.maxY - 1))
            path.addLine(to: CGPoint(x: bubble.maxX - 10, y: bubble.maxY - 1))
        } else {
            path.move(to: CGPoint(x: bubble.minX + 4, y: bubble.maxY - 12))
            path.addLine(to: CGPoint(x: rect.minX, y: bubble.maxY - 1))
            path.addLine(to: CGPoint(x: bubble.minX + 10, y: bubble.maxY - 1))
        }
        path.closeSubpath()
        return path
    }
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
