import SwiftUI

struct ProductionConversationRow: View {
    let conversation: Conversation
    var pending: UltraQueuedSend? = nil
    @ObservedObject private var customerCRM = CustomerCRMDirectory.shared
    @ObservedObject private var sessions = SessionDirectory.shared
    @ObservedObject private var drafts = ChatDraftStore.shared
    private var title: String { IsraeliPhonePresentation.copyValue(customerCRM.name(for: conversation)) }
    private var hasUnread: Bool { conversation.unread > 0 }
    private var draft: String { drafts.text(accountID: conversation.accountID ?? "default", chatJID: conversation.jid).trimmingCharacters(in: .whitespacesAndNewlines) }
    private var showsAccount: Bool { sessions.sessions.count > 1 }
    private func pendingTitle(_ state: String) -> String {
        switch state {
        case "uncertain": return "השליחה דורשת בדיקה בצ׳אט"
        case "failed": return "הודעה לא נשלחה · פתח את תור השליחה"
        case "sending": return "שולח הודעה…"
        default: return "הודעה ממתינה לחיבור"
        }
    }

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            avatar
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(title)
                        .font(.title3.weight(hasUnread ? .bold : .semibold))
                        .foregroundStyle(UltraPalette.ink)
                        .lineLimit(1)
                    Spacer(minLength: 8)
                    if conversation.lastMessageAt > 0 {
                        Text(UltraClock.listStamp(from: conversation.lastMessageAt))
                            .font(.caption2)
                            .monospacedDigit()
                            .foregroundStyle(hasUnread ? UltraPalette.badgeGreen : UltraPalette.muted)
                    }
                }
                HStack(alignment: .center, spacing: 6) {
                    previewLine
                    Spacer(minLength: 8)
                    if conversation.muted == true {
                        Image(systemName: "speaker.slash.fill")
                            .font(.caption2)
                            .foregroundStyle(UltraPalette.muted)
                            .accessibilityLabel("מושתק")
                    }
                    if conversation.pinned == true {
                        Image(systemName: "pin.fill")
                            .font(.caption2)
                            .foregroundStyle(UltraPalette.muted)
                            .accessibilityLabel("נעוץ")
                    }
                    UnreadBadge(count: conversation.unread)
                }
                if showsAccount || pending != nil {
                    HStack(spacing: 6) {
                        if showsAccount {
                            Text(sessions.name(for: conversation.accountID))
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(UltraPalette.accent)
                                .lineLimit(1)
                        }
                        if let pending {
                            Text(pendingTitle(pending.state))
                                .font(.caption2)
                                .foregroundStyle(["failed", "uncertain"].contains(pending.state) ? UltraPalette.warning : UltraPalette.muted)
                                .lineLimit(1)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var previewLine: some View {
        HStack(spacing: 4) {
            if draft.isEmpty, let symbol = InboxPreviewSymbol.systemImage(for: conversation.preview) {
                Image(systemName: symbol)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(UltraPalette.muted)
            }
            Group {
                if !draft.isEmpty {
                    (Text("טיוטה: ").foregroundColor(UltraPalette.warning) + Text(draft).foregroundColor(UltraPalette.secondary))
                } else {
                    Text(conversation.preview.isEmpty ? " " : conversation.preview)
                        .foregroundStyle(UltraPalette.secondary)
                }
            }
            .font(.subheadline)
            .lineLimit(1)
        }
    }

    private var avatar: some View {
        CustomerAvatarView(jid: conversation.jid, accountID: conversation.accountID, size: 64, name: title)
            .frame(width: 64, height: 64)
            .clipShape(Circle())
            .overlay {
                Circle().stroke(hasUnread ? UltraPalette.accent : Color.clear, lineWidth: hasUnread ? 3 : 0)
            }
            .padding(2)
    }
}
