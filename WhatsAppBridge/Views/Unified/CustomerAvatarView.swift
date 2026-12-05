import SwiftUI

enum ContactMark {
    private static let hues: [UInt32] = [
        0x4F46E5, 0xDB2777, 0x0891B2, 0xD97706,
        0x059669, 0x7C3AED, 0xE11D48, 0x2563EB
    ]

    static func color(for key: String) -> Color {
        var hash = 0
        for scalar in key.unicodeScalars {
            hash = (hash &* 31) &+ Int(scalar.value)
        }
        let hex = hues[abs(hash) % hues.count]
        return Color(
            red: Double((hex >> 16) & 255) / 255,
            green: Double((hex >> 8) & 255) / 255,
            blue: Double(hex & 255) / 255
        )
    }

    static func initials(name: String, jid: String) -> String {
        let parts = name.split(whereSeparator: { $0.isWhitespace }).prefix(2)
        let letters = parts.compactMap { $0.first }.map(String.init).joined()
        if !letters.isEmpty { return String(letters.prefix(2)) }
        let digits = jid.filter(\.isNumber)
        if digits.count >= 2 { return String(digits.suffix(2)) }
        return "•"
    }
}

struct CustomerAvatarView: View {
    let jid: String
    var accountID: String? = nil
    var size: CGFloat = 42
    var name: String = ""
    @State private var image: UIImage?
    @Environment(\.scenePhase) private var scenePhase
    private var identity: String { UserWorkspace.id + "|" + (accountID ?? "default") + "|" + jid }
    private var mark: Color { ContactMark.color(for: jid) }
    private var letters: String { ContactMark.initials(name: name, jid: jid) }
    var body: some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    mark
                    Text(letters)
                        .font(.system(size: max(13, size * 0.34), weight: .bold, design: .rounded))
                        .foregroundStyle(Color.white)
                        .minimumScaleFactor(0.5)
                }
            }
        }
        .frame(width: size, height: size).clipShape(Circle()).contentShape(Circle())
        .task(id: identity + "|" + String(describing: scenePhase)) {
            image = nil
            guard scenePhase == .active else { return }
            let token = identity
            // Refresh while visible, retry transient busy/offline failures.
            while !Task.isCancelled {
                if let loaded = await CustomerAvatarService.shared.image(jid: jid, accountID: accountID), token == identity, !Task.isCancelled { image = loaded }
                do { try await Task.sleep(for: .seconds(image == nil ? 15 : 300)) } catch { return }
            }
        }
    }
}
