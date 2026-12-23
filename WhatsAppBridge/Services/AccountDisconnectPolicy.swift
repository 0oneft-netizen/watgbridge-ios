import Foundation

enum AccountDisconnectPolicy {
    static let title = "ניתוק חשבון וואטסאפ"
    static let debounceInterval: TimeInterval = 25
    static let notificationKind = "account_disconnect"
    static let messageKind = "incoming_message"

    static func normalized(_ status: String) -> String {
        status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    static func isConnected(_ status: String) -> Bool {
        normalized(status) == "connected"
    }

    static func isRealDisconnect(_ status: String) -> Bool {
        ["disconnected", "logged_out", "reconnect_required"].contains(normalized(status))
    }

    static func isTransient(_ status: String) -> Bool {
        let value = normalized(status)
        return value.isEmpty
            || ["unknown", "connecting", "starting", "waiting_qr", "qr", "pairing"].contains(value)
    }

    static func isRealAlertReason(_ reason: String) -> Bool {
        isRealDisconnect(reason)
    }

    static func accountLabel(name: String, phone: String, fallback: String) -> String {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPhone = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        let formattedPhone: String
        if trimmedPhone.isEmpty {
            formattedPhone = ""
        } else if trimmedPhone.hasPrefix("+") {
            formattedPhone = trimmedPhone
        } else {
            formattedPhone = "+" + trimmedPhone
        }

        if !trimmedName.isEmpty && !formattedPhone.isEmpty && trimmedName != formattedPhone && trimmedName != trimmedPhone {
            return "\(trimmedName) (\(formattedPhone))"
        }
        if !trimmedName.isEmpty {
            return trimmedName
        }
        if !formattedPhone.isEmpty {
            return formattedPhone
        }
        return fallback
    }

    static func body(for label: String) -> String {
        "המספר \(label) התנתק — יש להתחבר מחדש באפליקציה."
    }

    struct AccountMemory: Equatable, Codable {
        var lastStatus: String
        var wasConnected: Bool
        var pendingSince: Date?
        var notified: Bool
        var seeded: Bool
    }

    struct Decision: Equatable {
        var memory: AccountMemory
        var shouldNotify: Bool
        var shouldClear: Bool
    }

    static func seed(status: String) -> AccountMemory {
        let current = normalized(status)
        return AccountMemory(
            lastStatus: current,
            wasConnected: isConnected(current),
            pendingSince: nil,
            notified: isRealDisconnect(current),
            seeded: true
        )
    }

    static func evaluate(
        previous: AccountMemory?,
        status: String,
        now: Date
    ) -> Decision {
        let current = normalized(status)
        guard var memory = previous, memory.seeded else {
            return Decision(memory: seed(status: current), shouldNotify: false, shouldClear: false)
        }

        if isConnected(current) {
            let shouldClear = memory.notified || memory.pendingSince != nil
            memory.lastStatus = current
            memory.wasConnected = true
            memory.pendingSince = nil
            memory.notified = false
            return Decision(memory: memory, shouldNotify: false, shouldClear: shouldClear)
        }

        memory.lastStatus = current

        if isTransient(current) {
            return Decision(memory: memory, shouldNotify: false, shouldClear: false)
        }

        guard memory.wasConnected, isRealDisconnect(current) else {
            memory.pendingSince = nil
            return Decision(memory: memory, shouldNotify: false, shouldClear: false)
        }

        if memory.notified {
            memory.pendingSince = nil
            return Decision(memory: memory, shouldNotify: false, shouldClear: false)
        }

        if memory.pendingSince == nil {
            memory.pendingSince = now
            return Decision(memory: memory, shouldNotify: false, shouldClear: false)
        }

        if now.timeIntervalSince(memory.pendingSince ?? now) >= debounceInterval {
            memory.notified = true
            memory.pendingSince = nil
            memory.wasConnected = false
            return Decision(memory: memory, shouldNotify: true, shouldClear: false)
        }

        return Decision(memory: memory, shouldNotify: false, shouldClear: false)
    }

    static func markNotified(_ memory: AccountMemory) -> AccountMemory {
        var next = memory
        next.notified = true
        next.pendingSince = nil
        next.wasConnected = false
        return next
    }
}
