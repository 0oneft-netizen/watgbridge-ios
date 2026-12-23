import Foundation

enum NotificationCapability {
    static let followUpLocalNotifications =
        true

    static let incomingMessageNotifications =
        false

    static let accountDisconnectNotifications =
        true

    // Incoming WhatsApp notifications while the
    // application is killed still require a real
    // background push path such as APNs/PWA.
    static let killedAppIncomingMessages =
        false
}
