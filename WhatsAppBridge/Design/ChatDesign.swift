import SwiftUI
import UIKit

enum ChatDesign {
    static let bubbleRadius =
        AppVisualDesign.bubbleRadius

    static let bubbleMaxWidth =
        AppVisualDesign.bubbleMaximumWidth

    static let incomingBubble =
        AppVisualDesign.incomingBubble

    static let outgoingBubble =
        AppVisualDesign.outgoingBubble

    static let chatBackground =
        AppVisualDesign.screenBackground

    static let subtleFill =
        Color(uiColor: .secondarySystemBackground)

    static let separator =
        AppVisualDesign.separator

    static let accent =
        AppVisualDesign.accent

    static func bubbleShape(
        fromMe: Bool,
        beginsGroup: Bool = true,
        endsGroup: Bool = true
    ) -> UnevenRoundedRectangle {
        WhatsAppVisualDesign.bubbleShape(
            fromMe: fromMe,
            beginsGroup: beginsGroup,
            endsGroup: endsGroup
        )
    }
}

struct ChatBubbleShape: Shape {
    let fromMe: Bool

    func path(in rect: CGRect) -> Path {
        let radius = ChatDesign.bubbleRadius

        var corners: UIRectCorner = [
            .topLeft,
            .topRight,
            .bottomLeft,
            .bottomRight
        ]

        if fromMe {
            corners.remove(.bottomRight)
        } else {
            corners.remove(.bottomLeft)
        }

        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(
                width: radius,
                height: radius
            )
        )

        return Path(path.cgPath)
    }
}

struct MessageStatusIcon: View {
    let fromMe: Bool
    let deliveryState: String?

    private var normalizedState: MessageDeliveryState {
        MessageDeliveryState(
            rawValue: deliveryState ?? ""
        ) ?? .sent
    }

    var body: some View {
        if fromMe {
            switch normalizedState {
            case .sending:
                Image(systemName: "clock")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(UltraPalette.muted)

            case .failed:
                Image(systemName: "exclamationmark.circle.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(UltraPalette.danger)

            case .sent:
                checkmarks(count: 1, isRead: false)

            case .delivered:
                checkmarks(count: 2, isRead: false)

            case .read:
                checkmarks(count: 2, isRead: true)
            }
        }
    }

    @ViewBuilder
    private func checkmarks(
        count: Int,
        isRead: Bool
    ) -> some View {
        HStack(spacing: -3) {
            Image(systemName: "checkmark")
                .font(.system(size: 11, weight: .bold))

            if count > 1 {
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
            }
        }
        .foregroundStyle(
            isRead
                ? UltraPalette.readReceipt
                : UltraPalette.muted
        )
        .accessibilityLabel(
            isRead
                ? "נקראה"
                : (count > 1 ? "נמסרה" : "נשלחה")
        )
    }
}

struct ChatDatePill: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(UltraPalette.secondary)
            .padding(.horizontal, 11)
            .padding(.vertical, 6)
            .background(UltraPalette.surface, in: Capsule())
    }
}

struct SenderIdentityPill: View {
    let name: String
    let accountName: String?

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(ChatDesign.accent)
                .frame(width: 6, height: 6)

            Text(name)
                .font(.caption.weight(.semibold))
                .lineLimit(1)

            if let accountName,
               !accountName.isEmpty {
                Text("•")
                    .foregroundStyle(.tertiary)

                Text(accountName)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }
}

struct UnreadBadge: View {
    let count: Int

    var body: some View {
        if count > 0 {
            Text(
                count > 99
                ? "99+"
                : "\(count)"
            )
            .font(.caption2.bold())
            .foregroundStyle(Color.white)
            .padding(.horizontal, 7)
            .frame(minWidth: 22, minHeight: 22)
            .background(UltraPalette.badgeGreen, in: Capsule())
            .accessibilityLabel("\(count) הודעות שלא נקראו")
        }
    }
}
