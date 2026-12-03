import SwiftUI

struct ProductionConversationRow: View {
    let conversation: Conversation
    @ObservedObject private var customerCRM = CustomerCRMDirectory.shared
    @ObservedObject private var sessions = SessionDirectory.shared
    @ObservedObject private var drafts = ChatDraftStore.shared
    @ObservedObject private var queue = UltraSendQueue.shared
    private var title: String { IsraeliPhonePresentation.copyValue(customerCRM.name(for: conversation)) }
    private var hasUnread: Bool { conversation.unread > 0 }
    private var draft: String { drafts.text(accountID: conversation.accountID ?? "default", chatJID: conversation.jid).trimmingCharacters(in: .whitespacesAndNewlines) }
    private var showsAccount: Bool { sessions.sessions.count > 1 }
    private var pending: UltraQueuedSend? {
        queue.items.filter { $0.account == (conversation.accountID ?? "default") && $0.chat == conversation.jid && $0.state != "sent" && $0.state != "cancelled" }.max { $0.created < $1.created }
    }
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
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(title)
                        .font(hasUnread ? UltraType.nameUnread : UltraType.name)
                        .foregroundStyle(UltraPalette.ink)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    if conversation.lastMessageAt > 0 {
                        Text(timeText)
                            .font(UltraType.time)
                            .monospacedDigit()
                            .foregroundStyle(hasUnread ? UltraPalette.accent : UltraPalette.muted)
                    }
                }
                HStack(alignment: .center, spacing: 6) {
                    previewLine
                    Spacer(minLength: 8)
                    if conversation.pinned == true {
                        Image(systemName: "pin.fill")
                            .font(.caption2)
                            .foregroundStyle(UltraPalette.accent)
                            .accessibilityLabel("נעוץ")
                    }
                    if conversation.muted == true {
                        Image(systemName: "speaker.slash.fill")
                            .font(.caption2)
                            .foregroundStyle(UltraPalette.muted)
                            .accessibilityLabel("מושתק")
                    }
                    UnreadBadge(count: conversation.unread)
                }
                if showsAccount || pending != nil {
                    HStack(spacing: 6) {
                        if showsAccount {
                            SessionMiniBadge(name: sessions.name(for: conversation.accountID))
                        }
                        if let pending {
                            Label(pendingTitle(pending.state), systemImage: ["failed", "uncertain"].contains(pending.state) ? "exclamationmark.circle.fill" : "clock")
                                .font(UltraType.meta)
                                .foregroundStyle(["failed", "uncertain"].contains(pending.state) ? UltraPalette.warning : UltraPalette.muted)
                                .lineLimit(1)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var previewLine: some View {
        HStack(spacing: 5) {
            if draft.isEmpty, let symbol = InboxPreviewSymbol.systemImage(for: conversation.preview) {
                Image(systemName: symbol)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(hasUnread ? UltraPalette.accent : UltraPalette.muted)
            }
            Group {
                if !draft.isEmpty {
                    (Text("טיוטה: ").foregroundColor(UltraPalette.warning) + Text(draft).foregroundColor(UltraPalette.secondary))
                } else {
                    Text(conversation.preview)
                        .foregroundStyle(hasUnread ? UltraPalette.ink.opacity(0.88) : UltraPalette.secondary)
                }
            }
            .font(UltraType.preview)
            .lineLimit(1)
        }
    }

    private var avatar: some View {
        CustomerAvatarView(jid: conversation.jid, accountID: conversation.accountID, size: 54)
            .frame(width: 54, height: 54)
            .clipShape(Circle())
            .overlay {
                Circle().stroke(hasUnread ? UltraPalette.accent : UltraPalette.hairline, lineWidth: hasUnread ? 1.5 : 0.5)
            }
    }

    private var timeText: String {
        var raw = conversation.lastMessageAt

        if raw > 10_000_000_000 {
            raw /= 1000
        }

        let date = Date(
            timeIntervalSince1970:
                TimeInterval(raw)
        )

        let calendar = Calendar.current

        if calendar.isDateInToday(date) {
            return date.formatted(
                date: .omitted,
                time: .shortened
            )
        }

        if calendar.isDateInYesterday(date) {
            return "אתמול"
        }

        let days =
            calendar.dateComponents(
                [.day],
                from:
                    calendar.startOfDay(
                        for: date
                    ),
                to:
                    calendar.startOfDay(
                        for: Date()
                    )
            ).day ?? 999

        if days < 7 {
            return date.formatted(
                .dateTime.weekday(.abbreviated)
            )
        }

        return date.formatted(
            .dateTime
                .day()
                .month(.twoDigits)
        )
    }
}
