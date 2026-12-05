import SwiftUI

@main
struct WhatsAppBridgeApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @ObservedObject private var appLock = AppLockStore.shared
    @ObservedObject private var access = UserAccessStore.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var revealApp = false

    init() { AppSettings.registerDefaults() }
    var body: some Scene {
        WindowGroup {
            ZStack {
                Group {
                    if access.checking {
                        LaunchSplash(status: access.error == nil ? "בודק התחברות…" : (access.error ?? ""))
                        if access.error != nil {
                            VStack {
                                Spacer()
                                Button("נסה שוב") { Task { await access.restore() } }
                                    .buttonStyle(.borderedProminent)
                                    .tint(.white)
                                    .foregroundStyle(UltraPalette.welcome)
                                    .disabled(access.busy)
                                    .padding(.bottom, 48)
                            }
                        }
                    } else if let user = access.user {
                        BusinessShellView()
                            .id(user.id)
                            .defaultAppStorage(UserWorkspace.defaults)
                            .opacity(appLock.enabled && appLock.locked ? 0 : 1)
                            .allowsHitTesting(!appLock.enabled || !appLock.locked)
                            .accessibilityHidden(appLock.enabled && appLock.locked)
                            .background(AppLockWindowBridge().frame(width: 0, height: 0))
                            .task {
                                RealtimeClient.shared.start()
                                await NotificationManager.shared.requestPermission()
                                guard access.user?.id == user.id else { return }
                                NotificationManager.shared.registerForPushNotifications()
                            }
                    } else {
                        UserAccessView()
                    }
                }
                if !revealApp && access.error == nil {
                    LaunchSplash(status: "ULTRA-SAP 2.0")
                        .transition(.opacity)
                        .allowsHitTesting(true)
                }
            }
            .task { await access.restore() }
            .task(id: access.checking) {
                guard !access.checking else { return }
                try? await Task.sleep(for: .milliseconds(900))
                withAnimation(UltraMotion.gentle) { revealApp = true }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active, access.user != nil { Task { await access.restore() } }
            }
        }
    }
}
