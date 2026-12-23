import Foundation
import UIKit
import UserNotifications

extension Notification.Name {
    static let openNotificationConversation =
        Notification.Name("openNotificationConversation")
}

@MainActor
final class NotificationManager:
    NSObject,
    UNUserNotificationCenterDelegate
{
    static let shared = NotificationManager()

    private enum ID {
        static let category = "WHATSAPP_MESSAGE"
        static let disconnect = "WHATSAPP_DISCONNECT"
        static let open = "OPEN_CHAT"
        static let reply = "REPLY_MESSAGE"
        static let markRead = "MARK_READ"
    }

    private override init() {
        super.init()

        AppSettings.registerDefaults()

        UNUserNotificationCenter.current().delegate = self

        configureCategories()
    }

    private func configureCategories() {
        let reply =
            UNTextInputNotificationAction(
                identifier: ID.reply,
                title: "Reply",
                options: [],
                textInputButtonTitle: "Send",
                textInputPlaceholder: "Message"
            )

        let markRead =
            UNNotificationAction(
                identifier: ID.markRead,
                title: "Mark as Read",
                options: []
            )

        let open =
            UNNotificationAction(
                identifier: ID.open,
                title: "Open",
                options: [.foreground]
            )

        let category =
            UNNotificationCategory(
                identifier: ID.category,
                actions: [
                    reply,
                    markRead,
                    open
                ],
                intentIdentifiers: [],
                options: [.customDismissAction]
            )

        let disconnect =
            UNNotificationCategory(
                identifier: ID.disconnect,
                actions: [open],
                intentIdentifiers: [],
                options: []
            )

        UNUserNotificationCenter.current()
            .setNotificationCategories([
                category,
                disconnect
            ])
    }

    func requestPermission() async {
        do {
            _ = try await
                UNUserNotificationCenter.current()
                    .requestAuthorization(
                        options: [
                            .alert,
                            .sound,
                            .badge
                        ]
                    )
        } catch {
            print(
                "Notification permission error:",
                error
            )
        }
    }

    func registerForPushNotifications() {
        UIApplication.shared
            .registerForRemoteNotifications()
    }

    func setBadgeCount(
        _ count: Int
    ) async {
        guard AppSettings.badge else {
            try? await
                UNUserNotificationCenter.current()
                    .setBadgeCount(0)
            return
        }

        try? await
            UNUserNotificationCenter.current()
                .setBadgeCount(
                    max(0, count)
                )
    }

    func showIncoming(
        message: RealtimeIncomingMessage,
        title: String,
        badge: Int
    ) async {
        _ = message
        _ = title
        _ = badge
        // Regular WhatsApp message alerts are delivered
        // through Telegram. The app only notifies on a
        // real account disconnect.
    }

    func showDisconnect(
        accountID: String,
        label: String
    ) async {
        guard AppSettings.notifications else {
            return
        }

        let content =
            UNMutableNotificationContent()

        content.title =
            AccountDisconnectPolicy.title

        content.body =
            AccountDisconnectPolicy.body(
                for: label
            )

        if AppSettings.sound {
            content.sound = .default
        }

        content.categoryIdentifier =
            ID.disconnect

        content.threadIdentifier =
            "disconnect|\(accountID)"

        content.userInfo = [
            "app_user_id": UserWorkspace.id,
            "account_id": accountID,
            "kind":
                AccountDisconnectPolicy
                    .notificationKind
        ]

        let request =
            UNNotificationRequest(
                identifier:
                    "disconnect.\(accountID)",
                content: content,
                trigger: nil
            )

        do {
            try await
                UNUserNotificationCenter.current()
                    .add(request)
        } catch {
            print(
                "Disconnect notification error:",
                error
            )
        }
    }

    func clearDisconnect(
        accountID: String
    ) async {
        let identifier =
            "disconnect.\(accountID)"
        UNUserNotificationCenter.current()
            .removeDeliveredNotifications(
                withIdentifiers: [identifier]
            )
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(
                withIdentifiers: [identifier]
            )
    }

    func clearMessageNotifications() async {
        let center =
            UNUserNotificationCenter.current()
        let delivered =
            await center.deliveredNotifications()
        let pending =
            await center.pendingNotificationRequests()

        let deliveredIDs =
            delivered.compactMap { notification -> String? in
                isMessageNotification(
                    notification.request.content
                )
                ? notification.request.identifier
                : nil
            }

        let pendingIDs =
            pending.compactMap { request -> String? in
                isMessageNotification(request.content)
                ? request.identifier
                : nil
            }

        if !deliveredIDs.isEmpty {
            center.removeDeliveredNotifications(
                withIdentifiers: deliveredIDs
            )
        }

        if !pendingIDs.isEmpty {
            center.removePendingNotificationRequests(
                withIdentifiers: pendingIDs
            )
        }
    }

    private func isMessageNotification(
        _ content: UNNotificationContent
    ) -> Bool {
        if content.categoryIdentifier == ID.category {
            return true
        }

        let kind =
            content.userInfo["kind"] as? String
        if kind == AccountDisconnectPolicy.messageKind {
            return true
        }

        return content.userInfo["message_id"] != nil
            && content.userInfo["chat_jid"] != nil
    }

    private func routeToChat(
        accountID: String,
        chatJID: String
    ) {
        NotificationCenter.default.post(
            name:
                .openNotificationConversation,
            object: nil,
            userInfo: [
                "account_id": accountID,
                "chat_jid": chatJID
            ]
        )
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification:
            UNNotification
    ) async -> UNNotificationPresentationOptions {
        let content = notification.request.content
        guard UserWorkspace.ownsNotification(content.userInfo) else { return [] }
        if content.categoryIdentifier == "WHATSAPP_MESSAGE"
            || (content.userInfo["message_id"] != nil && content.userInfo["chat_jid"] != nil) {
            return []
        }
        var options:
            UNNotificationPresentationOptions =
                [.banner, .list]

        if AppSettings.sound {
            options.insert(.sound)
        }

        if AppSettings.badge {
            options.insert(.badge)
        }

        return options
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response:
            UNNotificationResponse
    ) async {
        let info =
            response.notification
                .request
                .content
                .userInfo
        guard UserWorkspace.ownsNotification(info) else { return }

        guard
            let accountID =
                info["account_id"] as? String,
            let chatJID =
                info["chat_jid"] as? String
        else {
            return
        }

        switch response.actionIdentifier {

        case ID.reply:
            guard
                let textResponse =
                    response
                        as? UNTextInputNotificationResponse
            else {
                return
            }

            let text =
                textResponse.userText
                    .trimmingCharacters(
                        in: .whitespacesAndNewlines
                    )

            guard !text.isEmpty else {
                return
            }

            try? await APIClient.shared
                .sendMessage(
                    chatJID: chatJID,
                    text: text,
                    accountID: accountID
                )

        case ID.markRead:
            try? await APIClient.shared
                .markRead(
                    chatJID: chatJID,
                    accountID: accountID
                )

        case ID.open,
             UNNotificationDefaultActionIdentifier:
            await MainActor.run {
                self.routeToChat(
                    accountID: accountID,
                    chatJID: chatJID
                )
            }

        default:
            break
        }
    }
}
