import Foundation

@main
struct AccountDisconnectPolicyTests {
    static func main() {
        let start = Date(timeIntervalSince1970: 1_000)

        expect(
            AccountDisconnectPolicy.accountLabel(name: "חנות", phone: "972501111111", fallback: "a")
                == "חנות (+972501111111)",
            "label includes name and phone"
        )
        expect(
            AccountDisconnectPolicy.body(for: "חנות (+972501111111)")
                == "המספר חנות (+972501111111) התנתק — יש להתחבר מחדש באפליקציה.",
            "hebrew disconnect body"
        )
        expect(AccountDisconnectPolicy.title == "ניתוק חשבון וואטסאפ", "hebrew disconnect title")

        let firstLoad = AccountDisconnectPolicy.evaluate(previous: nil, status: "unknown", now: start)
        expect(!firstLoad.shouldNotify, "launch loading does not notify")
        expect(!firstLoad.memory.wasConnected, "unknown launch is not treated as connected")

        let alreadyDown = AccountDisconnectPolicy.evaluate(previous: nil, status: "disconnected", now: start)
        expect(!alreadyDown.shouldNotify, "already disconnected on first launch does not notify")
        expect(alreadyDown.memory.notified, "already disconnected is remembered")

        var memory = AccountDisconnectPolicy.seed(status: "connected")
        let blip = AccountDisconnectPolicy.evaluate(previous: memory, status: "disconnected", now: start)
        expect(!blip.shouldNotify, "first disconnected poll starts debounce")
        memory = blip.memory

        let reconnecting = AccountDisconnectPolicy.evaluate(
            previous: memory,
            status: "connecting",
            now: start.addingTimeInterval(8)
        )
        expect(!reconnecting.shouldNotify, "auto-reconnect stays silent")
        memory = reconnecting.memory

        let restored = AccountDisconnectPolicy.evaluate(
            previous: memory,
            status: "connected",
            now: start.addingTimeInterval(12)
        )
        expect(!restored.shouldNotify, "brief reconnect does not notify")
        expect(restored.shouldClear, "reconnect clears a pending disconnect")
        memory = restored.memory

        let downAgain = AccountDisconnectPolicy.evaluate(
            previous: memory,
            status: "logged_out",
            now: start.addingTimeInterval(20)
        )
        expect(!downAgain.shouldNotify, "logout waits for debounce")
        memory = downAgain.memory

        let stillDown = AccountDisconnectPolicy.evaluate(
            previous: memory,
            status: "logged_out",
            now: start.addingTimeInterval(46)
        )
        expect(stillDown.shouldNotify, "stable logout after debounce notifies once")
        memory = stillDown.memory

        let repeatDown = AccountDisconnectPolicy.evaluate(
            previous: memory,
            status: "disconnected",
            now: start.addingTimeInterval(80)
        )
        expect(!repeatDown.shouldNotify, "same disconnect is not repeated")

        let neverConnected = AccountDisconnectPolicy.evaluate(
            previous: AccountDisconnectPolicy.seed(status: "waiting_qr"),
            status: "disconnected",
            now: start
        )
        expect(!neverConnected.shouldNotify, "never-connected account does not notify")

        print("PASS: disconnect policy ignores launch, blips and duplicate alerts")
    }

    private static func expect(_ condition: Bool, _ message: String) {
        if !condition {
            fputs("FAIL: \(message)\n", stderr)
            exit(1)
        }
    }
}
