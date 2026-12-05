import SwiftUI
import UIKit

struct UserAccessView: View {
    @ObservedObject private var access = UserAccessStore.shared
    @State private var activation = false
    @State private var username = ""
    @State private var password = ""
    @State private var confirmation = ""
    @State private var code = ""
    @State private var failure: String?
    var body: some View {
        ZStack {
            UltraPalette.canvas.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 0) {
                    UltraWelcomeHeader(
                        title: activation ? "חשבון חדש" : "ברוכים הבאים",
                        subtitle: "הצ׳אטים, הלקוחות והסשנים של החשבון שלך נשמרים גם בכניסה ממכשיר נוסף."
                    )
                    VStack(alignment: .leading, spacing: 16) {
                        Text(activation ? "הפעלת חשבון" : "כניסה")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(UltraPalette.ink)
                        AccessField(title: "שרת", text: .constant(UserWorkspace.serverURL.host ?? UserWorkspace.serverURL.absoluteString), secure: false, locked: true)
                        if activation {
                            AccessField(title: "קוד הפעלה אישי", text: $code, secure: false)
                        }
                        AccessField(title: "שם משתמש", text: $username, secure: false, contentType: .username)
                        AccessField(title: "סיסמה", text: $password, secure: true, contentType: activation ? .newPassword : .password)
                        if activation {
                            AccessField(title: "אימות סיסמה", text: $confirmation, secure: true, contentType: .newPassword)
                            Text("שם משתמש: 3–32 אותיות באנגלית, מספרים או הסימנים . _ -\nסיסמת חשבון: לפחות 6 תווים. קוד נעילת האפליקציה מוגדר בנפרד.")
                                .font(.caption)
                                .foregroundStyle(UltraPalette.secondary)
                        }
                        if let message = failure ?? access.error {
                            Text(message)
                                .font(.subheadline)
                                .foregroundStyle(UltraPalette.danger)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        Button(action: submit) {
                            ZStack {
                                if access.busy {
                                    ProgressView().tint(.white)
                                } else {
                                    Text(activation ? "יצירת החשבון" : "התחברות")
                                        .font(.body.weight(.semibold))
                                }
                            }
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(UltraPalette.accentDeep, in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .disabled(access.busy || username.isEmpty || password.isEmpty || (activation && code.isEmpty))
                        Button(activation ? "כבר יש לי חשבון — התחברות" : "יש לי קוד הפעלה — חשבון חדש") {
                            activation.toggle(); failure = nil; password = ""; confirmation = ""
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(UltraPalette.accent)
                        .frame(maxWidth: .infinity)
                        Text("לשחזור סיסמה פנה למנהל השירות. קוד הפעלה משמש פעם אחת ואינו מאפס חשבון קיים.")
                            .font(.caption)
                            .foregroundStyle(UltraPalette.secondary)
                    }
                    .padding(22)
                    .background(UltraPalette.surface, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .padding(.horizontal, 16)
                    .padding(.top, -28)
                    .padding(.bottom, 28)
                }
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .tint(UltraPalette.accent)
    }

    private func submit() {
        Task {
            failure = nil
            if activation && password != confirmation { failure = "הסיסמאות אינן תואמות."; return }
            do {
                try await access.signIn(username: username, password: password, code: activation ? code : nil)
                password = ""; confirmation = ""; code = ""
            } catch { failure = error.localizedDescription }
        }
    }
}

struct LaunchSplash: View {
    var status: String
    @State private var spin = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.12, green: 0.09, blue: 0.35), UltraPalette.accent, Color.black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.25), lineWidth: 10)
                        .frame(width: 132, height: 132)
                    Circle()
                        .trim(from: 0.05, to: 0.78)
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .frame(width: 132, height: 132)
                        .rotationEffect(.degrees(spin ? 360 : 0))
                    Text("U")
                        .font(.system(size: 64, weight: .black, design: .rounded))
                        .foregroundStyle(Color.white)
                }
                Text("ULTRA-SAP")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundStyle(Color.white)
                Text(status)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(Color.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 1.15).repeatForever(autoreverses: false)) {
                spin = true
            }
        }
        .accessibilityElement(children: .combine)
    }
}

struct UltraWelcomeHeader: View {
    var title: String
    var subtitle: String

    var body: some View {
        VStack(spacing: 12) {
            Spacer(minLength: 36)
            LaunchMark(size: 96)
            Text("ULTRA-SAP")
                .font(.system(size: 40, weight: .black, design: .rounded))
                .foregroundStyle(Color.white)
            Text(title)
                .font(.title2.weight(.bold))
                .foregroundStyle(Color.white)
            Text(subtitle)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.white.opacity(0.86))
                .padding(.horizontal, 28)
            Spacer(minLength: 48)
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 340)
        .background(
            LinearGradient(
                colors: [Color(red: 0.12, green: 0.09, blue: 0.35), UltraPalette.accent],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}

private struct LaunchMark: View {
    var size: CGFloat
    @State private var spin = false

    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.28), lineWidth: 8)
            Circle()
                .trim(from: 0.08, to: 0.7)
                .stroke(Color.white, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(spin ? 360 : 0))
            Text("U")
                .font(.system(size: size * 0.42, weight: .black, design: .rounded))
                .foregroundStyle(Color.white)
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) { spin = true }
        }
    }
}

private struct AccessField: View {
    let title: String
    @Binding var text: String
    var secure: Bool
    var locked: Bool = false
    var contentType: UITextContentType? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(UltraPalette.accent)
            Group {
                if secure {
                    SecureField("", text: $text)
                } else {
                    TextField("", text: $text)
                }
            }
            .textContentType(contentType)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .disabled(locked)
            .font(.body)
            .foregroundStyle(UltraPalette.ink)
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .background(UltraPalette.fill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }
}

struct UserAccountView: View {
    @ObservedObject private var access = UserAccessStore.shared
    @State private var confirm = false
    @State private var error: String?
    var body: some View {
        Form {
            Section("החשבון שלי") {
                LabeledContent("שם משתמש", value: access.user?.username ?? "")
                LabeledContent("סוג חשבון", value: access.user?.owner == true ? "Owner" : "משתמש")
                Text("הנתונים נשמרים בשרת ושייכים לחשבון הזה. התנתקות אינה מוחקת צ׳אטים או סשנים.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section {
                Button("התנתקות", role: .destructive) { confirm = true }.disabled(access.busy)
                if access.busy { ProgressView() }
                if let error { Text(error).foregroundStyle(.red) }
            }
        }
        .navigationTitle("החשבון שלי")
        .confirmationDialog("להתנתק מהחשבון?", isPresented: $confirm, titleVisibility: .visible) {
            Button("התנתקות", role: .destructive) {
                Task { do { try await access.signOut() } catch { self.error = error.localizedDescription } }
            }
        }
    }
}
