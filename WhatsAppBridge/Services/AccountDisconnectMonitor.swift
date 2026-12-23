import Foundation

@MainActor
final class AccountDisconnectMonitor {
    static let shared = AccountDisconnectMonitor()

    private var task: Task<Void, Never>?
    private var memories: [String: AccountDisconnectPolicy.AccountMemory] = [:]
    private var lastAlertID: Int64 = 0
    private var alertsSeeded = false
    private var scope = ""

    private init() {}

    func start() {
        guard UserWorkspace.id != "signed-out" else { return }
        restoreIfNeeded()
        guard task == nil else { return }

        task = Task { [weak self] in
            while !Task.isCancelled {
                await self?.refresh()
                do {
                    try await Task.sleep(for: .seconds(8))
                } catch {
                    return
                }
            }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
    }

    func resetForUser() {
        stop()
        memories = [:]
        lastAlertID = 0
        alertsSeeded = false
        scope = ""
    }

    func refresh() async {
        let workspace = UserWorkspace.id
        guard workspace != "signed-out" else { return }
        restoreIfNeeded()

        await SessionDirectory.shared.refresh()
        guard UserWorkspace.id == workspace else { return }

        await evaluateAccounts(workspace: workspace)
        await evaluateServerAlerts(workspace: workspace)
        persist()
    }

    private func evaluateAccounts(workspace: String) async {
        let now = Date()
        let sessions = SessionDirectory.shared.sessions
        guard !sessions.isEmpty else { return }

        for (accountID, session) in sessions {
            let decision = AccountDisconnectPolicy.evaluate(
                previous: memories[accountID],
                status: session.status,
                now: now
            )
            memories[accountID] = decision.memory

            if decision.shouldClear {
                await NotificationManager.shared.clearDisconnect(accountID: accountID)
            }

            if decision.shouldNotify {
                let label = AccountDisconnectPolicy.accountLabel(
                    name: session.name,
                    phone: session.phone,
                    fallback: session.effectiveName
                )
                await NotificationManager.shared.showDisconnect(
                    accountID: accountID,
                    label: label
                )
            }
        }

        let known = Set(sessions.keys)
        memories = memories.filter { known.contains($0.key) }
        _ = workspace
    }

    private func evaluateServerAlerts(workspace: String) async {
        do {
            let alerts: [UltraSessionAlert] = try await UltraCompleteAPI.request(
                "features/session-alerts",
                workspace: workspace
            )
            guard UserWorkspace.id == workspace else { return }

            let newest = alerts.map(\.id).max() ?? lastAlertID
            if !alertsSeeded {
                lastAlertID = newest
                alertsSeeded = true
                persist()
                return
            }

            let fresh = alerts
                .filter { $0.id > lastAlertID }
                .sorted { $0.id < $1.id }

            for alert in fresh {
                lastAlertID = max(lastAlertID, alert.id)
                guard AccountDisconnectPolicy.isRealAlertReason(alert.reason) else { continue }

                var memory = memories[alert.accountID] ?? AccountDisconnectPolicy.seed(status: "connected")
                if memory.notified { continue }

                memory = AccountDisconnectPolicy.markNotified(memory)
                memories[alert.accountID] = memory

                let session = SessionDirectory.shared.session(for: alert.accountID)
                let label = AccountDisconnectPolicy.accountLabel(
                    name: session?.name ?? alert.name,
                    phone: session?.phone ?? "",
                    fallback: alert.name.isEmpty ? alert.accountID : alert.name
                )
                await NotificationManager.shared.showDisconnect(
                    accountID: alert.accountID,
                    label: label
                )
            }

            lastAlertID = max(lastAlertID, newest)
        } catch {
            return
        }
    }

    private func restoreIfNeeded() {
        let workspace = UserWorkspace.id
        guard workspace != scope else { return }
        scope = workspace
        memories = [:]
        lastAlertID = 0
        alertsSeeded = false

        let defaults = UserWorkspace.defaults
        if let data = defaults.data(forKey: Keys.memories),
           let decoded = try? JSONDecoder().decode([String: AccountDisconnectPolicy.AccountMemory].self, from: data) {
            memories = decoded
        }
        lastAlertID = Int64(defaults.integer(forKey: Keys.lastAlertID))
        alertsSeeded = defaults.bool(forKey: Keys.alertsSeeded)
    }

    private func persist() {
        guard UserWorkspace.id == scope, scope != "signed-out" else { return }
        let defaults = UserWorkspace.defaults
        if let data = try? JSONEncoder().encode(memories) {
            defaults.set(data, forKey: Keys.memories)
        }
        defaults.set(Int(lastAlertID), forKey: Keys.lastAlertID)
        defaults.set(alertsSeeded, forKey: Keys.alertsSeeded)
    }

    private enum Keys {
        static let memories = "ultra.disconnect.memories"
        static let lastAlertID = "ultra.disconnect.lastAlertID"
        static let alertsSeeded = "ultra.disconnect.alertsSeeded"
    }
}
