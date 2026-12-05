import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss)
    private var dismiss

    @AppStorage(AppSettings.notificationsEnabled)
    private var notificationsEnabled = true

    @AppStorage(AppSettings.notificationPreview)
    private var notificationPreview = true

    @AppStorage(AppSettings.notificationSound)
    private var notificationSound = true

    @AppStorage(AppSettings.badgeEnabled)
    private var badgeEnabled = true

    @AppStorage(AppSettings.hapticsEnabled)
    private var hapticsEnabled = true

    @ObservedObject
    private var sessions = SessionDirectory.shared

    @ObservedObject private var access = UserAccessStore.shared

    var body: some View {
        NavigationStack {
            List {
                accountSection
                Section("החשבון") {
                    NavigationLink { UserAccountView() } label: { Label("החשבון שלי", systemImage: "person.crop.circle") }
                }

                Section {
                    NavigationLink {
                        SessionsManagementView()
                    } label: {
                        settingsRow(
                            icon: "iphone.gen3",
                            title: "חשבונות WhatsApp",
                            subtitle:
                                sessionSummary,
                            tint:
                                AppVisualDesign.accent
                        )
                    }

                    NavigationLink {
                        QuickRepliesView()
                    } label: {
                        settingsRow(
                            icon:
                                "text.bubble.fill",
                            title:
                                "תשובות מהירות",
                            subtitle:
                                "תשובות עסקיות שמורות",
                            tint: .blue
                        )
                    }
                }

                Section("ULTRA-SAP Voice") {
                    NavigationLink { UltraVoiceSettingsView() } label: {
                        Label("אפקטים לקול בשיחה", systemImage: "waveform")
                    }
                }

                Section("התראות") {
                    Toggle(
                        "התראות",
                        isOn:
                            $notificationsEnabled
                    )

                    Toggle(
                        "תצוגה מקדימה של הודעות",
                        isOn:
                            $notificationPreview
                    )
                    .disabled(
                        !notificationsEnabled
                    )

                    Toggle(
                        "צלילים",
                        isOn:
                            $notificationSound
                    )
                    .disabled(
                        !notificationsEnabled
                    )

                    Toggle(
                        "מונה הודעות",
                        isOn:
                            $badgeEnabled
                    )
                }

                Section("אפליקציה") {
                    NavigationLink {
                        AppLockSettingsView()
                    } label: {
                        Label("נעילת אפליקציה", systemImage: "lock.shield")
                    }

                    Toggle(
                        "רטט",
                        isOn:
                            $hapticsEnabled
                    )

                    NavigationLink {
                        PushDiagnosticsView()
                    } label: {
                        settingsRow(
                            icon:
                                "bell.badge.fill",
                            title:
                                "בדיקת התראות",
                            subtitle:
                                "מצב הרשמה וקבלת התראות",
                            tint: .orange
                        )
                    }
                }

                Section("אחסון") {
                    NavigationLink { StorageManagementView() } label: {
                        settingsRow(icon: "internaldrive", title: "אחסון ומדיה", subtitle: "ניהול קבצים שהורדו", tint: .green)
                    }
                }

                Section("אודות") {
                    LabeledContent(
                        "אפליקציה",
                        value:
                            "ULTRA-SAP"
                    )

                    LabeledContent(
                        "גרסה",
                        value: version
                    )
                }
            }
            .listStyle(.insetGrouped)
            .modifier(WhatsAppListStyle())
            .navigationTitle("הגדרות")
            .navigationBarTitleDisplayMode(
                .large
            )
            .tint(
                AppVisualDesign.accent
            )
            .task {
                if sessions.sessions.isEmpty {
                    await sessions.refresh()
                }
            }
        }
    }

    private var accountSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 14) {
                    ZStack {
                        Circle().fill(Color.white.opacity(0.2))
                        Text(ContactMark.initials(name: access.user?.username ?? "", jid: access.user?.id ?? "ultra"))
                            .font(.title2.weight(.black))
                            .foregroundStyle(Color.white)
                    }
                    .frame(width: 72, height: 72)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("ULTRA-SAP")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Color.white.opacity(0.8))
                        Text(access.user?.username ?? "החשבון שלי")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Color.white)
                        Text(sessionSummary)
                            .font(.subheadline)
                            .foregroundStyle(Color.white.opacity(0.85))
                    }
                    Spacer(minLength: 0)
                }
                Text("גרסה \(version)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.16), in: Capsule())
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [UltraPalette.accentDeep, UltraPalette.accent],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
            .listRowBackground(Color.clear)
        }
    }

    private var sessionSummary: String {
        let values =
            Array(sessions.sessions.values)

        let connected =
            values.filter {
                $0.status
                    .lowercased()
                    == "connected"
            }.count

        if values.isEmpty {
            return "אין חשבונות מחוברים"
        }

        if connected == values.count {
            return values.count == 1
                ? "חשבון אחד מחובר"
                : "\(values.count) חשבונות מחוברים"
        }

        return "\(connected) מתוך \(values.count) מחוברים"
    }

    @ViewBuilder
    private func settingsRow(
        icon: String,
        title: String,
        subtitle: String,
        tint: Color
    ) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(
                    cornerRadius: 5,
                    style: .continuous
                )
                .fill(tint)

                Image(
                    systemName: icon
                )
                .font(
                    .system(
                        size: 15,
                        weight: .semibold
                    )
                )
                .foregroundStyle(.white)
            }
            .frame(
                width: 30,
                height: 30
            )

            VStack(
                alignment: .leading,
                spacing: 2
            ) {
                Text(title)
                    .foregroundStyle(
                        .primary
                    )

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(
                        .secondary
                    )
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 4)
    }

    private var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "2.0"
        let build = info?["CFBundleVersion"] as? String ?? "20"
        return "\(short) (\(build))"
    }
}
