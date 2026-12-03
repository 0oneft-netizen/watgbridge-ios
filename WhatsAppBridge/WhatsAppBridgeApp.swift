import SwiftUI

@main
struct WhatsAppBridgeApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @ObservedObject private var appLock = AppLockStore.shared
    @ObservedObject private var access = UserAccessStore.shared
    @Environment(\.scenePhase) private var scenePhase

    init() { AppSettings.registerDefaults() }
    var body: some Scene {
        WindowGroup {
            Group {
                if access.checking {
                    ZStack {
                        UltraPalette.welcome.ignoresSafeArea()
                        VStack(spacing: 16) {
                            Image(systemName: "bubble.left.and.bubble.right.fill")
                                .font(.system(size: 42, weight: .semibold))
                                .foregroundStyle(Color.white)
                            Text("ULTRA-SAP")
                                .font(.largeTitle.weight(.bold))
                                .foregroundStyle(Color.white)
                            ProgressView().tint(.white)
                            Text("בודק התחברות…")
                                .font(.subheadline)
                                .foregroundStyle(Color.white.opacity(0.85))
                            if let error = access.error {
                                Text(error).multilineTextAlignment(.center).foregroundStyle(Color.white)
                                Button("נסה שוב") { Task { await access.restore() } }.disabled(access.busy)
                                    .buttonStyle(.borderedProminent)
                                    .tint(.white)
                                    .foregroundStyle(UltraPalette.welcome)
                            }
                        }
                        .padding()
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
            .task { await access.restore() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active, access.user != nil { Task { await access.restore() } }
            }
        }
    }
}
