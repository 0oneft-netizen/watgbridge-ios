import SwiftUI

struct CustomerProfileSummary: View {
    let conversation:
        Conversation

    let messages:
        [Message]

    @ObservedObject
    private var sessions =
        SessionDirectory.shared

    var body: some View {
        VStack(spacing: 12) {
            CustomerAvatarView(
                jid:
                    conversation.jid, accountID: conversation.accountID
            )
            .frame(
                width: 108,
                height: 108
            )
            .clipShape(Circle())
            .overlay {
                Circle().stroke(UltraPalette.hairline, lineWidth: 1)
            }

            Text(customerName)
                .font(.title2.weight(.bold))
                .multilineTextAlignment(.center)

            if !customerPhone.isEmpty {
                Text(customerPhone)
                    .foregroundStyle(
                        .secondary
                    )
            }

            SessionRouteBadge(
                name:
                    sessions.name(
                        for:
                            conversation
                                .accountID
                            ?? "default"
                    )
            )

            HStack {
                metric(
                    ProfileMediaFilter
                        .media(
                            messages
                        )
                        .count,
                    "מדיה"
                )

                metric(
                    ProfileMediaFilter
                        .documents(
                            messages
                        )
                        .count,
                    "מסמכים"
                )

                metric(
                    MessageLinkExtractor
                        .links(
                            in:
                                messages
                        )
                        .count,
                    "קישורים"
                )
            }
        }
        .frame(
            maxWidth:
                .infinity
        )
        .padding(
            .vertical,
            18
        )
    }

    private var customerName: String {
        let name = conversation.name
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        return name.isEmpty
            ? customerPhone
            : name
    }

    private var customerPhone:
        String {
        ChatIdentity
            .customerPhone(
                from:
                    conversation.jid
            )
    }

    private func metric(
        _ value: Int,
        _ title: String
    ) -> some View {

        VStack(spacing: 2) {
            Text("\(value)")
                .font(.title3.weight(.semibold))
                .foregroundStyle(UltraPalette.ink)
                .monospacedDigit()

            Text(title)
                .font(UltraType.meta)
                .foregroundStyle(UltraPalette.secondary)
        }
        .frame(
            maxWidth:
                .infinity
        )
    }
}
