import SwiftUI

struct AccountSwitcherBar: View {
    @ObservedObject var sessions: SessionDirectory
    @Binding var selectedAccountID: String?

    var body: some View {
        let ids = sessions.sessions.keys.sorted()
        if !ids.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if ids.count > 1 {
                        chip(title: "כל החשבונות", systemImage: "square.stack.3d.up", selected: selectedAccountID == nil) {
                            selectedAccountID = nil
                        }
                    }
                    ForEach(ids, id: \.self) { id in
                        chip(
                            title: sessions.name(for: id),
                            systemImage: "phone.fill",
                            selected: ids.count == 1 || selectedAccountID == id
                        ) {
                            guard ids.count > 1 else { return }
                            UltraHaptic.selection()
                            selectedAccountID = selectedAccountID == id ? nil : id
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            .background(UltraPalette.canvas)
        }
    }

    private func chip(title: String, systemImage: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.caption2.weight(.bold))
                Text(title)
                    .lineLimit(1)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(selected ? Color.white : UltraPalette.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(selected ? UltraPalette.accentDeep : UltraPalette.fill, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}
