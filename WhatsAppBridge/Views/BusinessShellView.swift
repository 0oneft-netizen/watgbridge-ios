import SwiftUI
import UIKit

struct BusinessShellView: View {
    @State private var selection = 0
    @Environment(\.scenePhase) private var ultraScenePhase

    var body: some View {
        TabView(selection: $selection) {
            ConversationsView()
                .tabItem {
                    Label("צ׳אטים", systemImage: "bubble.left.and.bubble.right.fill")
                }
                .tag(0)

            CustomersView()
                .tabItem {
                    Label("אנשי קשר", systemImage: "person.crop.circle")
                }
                .tag(1)

            CatalogView()
                .tabItem {
                    Label("קטלוג", systemImage: "bag")
                }
                .tag(2)

            BusinessToolsView()
                .tabItem {
                    Label("כלים", systemImage: "square.grid.2x2")
                }
                .tag(3)

            SettingsView()
                .tabItem {
                    Label("הגדרות", systemImage: "gearshape")
                }
                .tag(4)
        }
        .task { await CustomerCRMDirectory.shared.refresh() }
        .task(id: ultraScenePhase) {
            guard ultraScenePhase == .active else { return }
            while !Task.isCancelled {
                UltraSendQueue.shared.kick()
                do { try await Task.sleep(for: .seconds(12)) } catch { return }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            RealtimeClient.shared.stop()
            RealtimeClient.shared.start()
            Task { await CustomerCRMDirectory.shared.refresh() }
        }
        .tint(UltraPalette.accent)
        .toolbarBackground(UltraPalette.surface, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .onChange(of: selection) { _, _ in
            UltraHaptic.selection()
        }
    }
}
