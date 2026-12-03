import SwiftUI

struct ConversationsView: View {
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject private var sessions = SessionDirectory.shared
    @ObservedObject private var draftStore = ChatDraftStore.shared
    @ObservedObject private var sendQueue = UltraSendQueue.shared
    @State private var chatFilter: BusinessChatFilter = .all
    @State private var selectedAccountID: String?
    @State private var isRefreshing = false
    @State private var refreshAgain = false
    @State private var loadError: String?
    @State private var didLoad = false
    @State private var conversations: [Conversation] = []
    @State private var searchText = ""
    @State private var showSettings = false
    @State private var showNewChat = false
    @State private var snapshotDate: Date?
    @State private var lastRefreshStarted = Date.distantPast

    @State private var notificationConversation:
        Conversation?

    private var attentionRoutes: Set<String> {
        Set(sendQueue.items.filter { ["failed", "uncertain"].contains($0.state) }.map { $0.account + "|" + $0.chat })
    }
    private var sortedConversations: [Conversation] {
        let attentionRoutes = self.attentionRoutes
        return conversations
            .filter { selectedAccountID == nil || ($0.accountID ?? "default") == selectedAccountID }
            .filter { conversation in
                !searchText.isEmpty || chatFilter.includes(conversation,
                    hasDraft: !draftStore.text(accountID: conversation.accountID ?? "default", chatJID: conversation.jid).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                    needsAttention: attentionRoutes.contains((conversation.accountID ?? "default") + "|" + conversation.jid))
            }
            .filter { !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || $0.archived != true }
            .filter {
                searchText.isEmpty ||
                $0.displayName.localizedCaseInsensitiveContains(searchText) ||
                $0.preview.localizedCaseInsensitiveContains(searchText) ||
                CustomerCRMDirectory.shared.name(for: $0).localizedCaseInsensitiveContains(searchText) ||
                matchesCustomerPhone($0, query: searchText)
            }
            .sorted {
                let leftPinned = $0.pinned == true
                let rightPinned = $1.pinned == true

                if leftPinned != rightPinned {
                    return leftPinned && !rightPinned
                }

                return $0.lastMessageAt > $1.lastMessageAt
            }
    }

    private var backgroundRefreshPublisher:
        NotificationCenter.Publisher
    {
        NotificationCenter.default.publisher(
            for: .backgroundRefreshRequested
        )
    }

    var body: some View {
        let visibleConversations = sortedConversations
        return NavigationStack {
            List {
                filterBar
                    .listRowSeparator(.hidden)
                    .listRowBackground(WhatsAppVisualDesign.background)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 8, trailing: 16))
                HStack {
                    Text("\(visibleConversations.count) צ׳אטים")
                    Spacer()
                    Text("\(visibleConversations.reduce(0) { $0 + max(0, $1.unread) }) הודעות שלא נקראו")
                }
                .font(UltraType.meta)
                .foregroundStyle(UltraPalette.secondary)
                .listRowSeparator(.hidden)
                .listRowBackground(WhatsAppVisualDesign.background)
                .listRowInsets(EdgeInsets(top: 0, leading: 18, bottom: 6, trailing: 18))
                if let snapshotDate {
                    HStack(spacing: 6) {
                        if isRefreshing { ProgressView().controlSize(.mini) }
                        Text(loadError == nil ? "עודכן " + snapshotDate.formatted(date: .omitted, time: .shortened) : "מוצג העותק ששמור באייפון")
                    }
                    .font(UltraType.meta)
                    .foregroundStyle(UltraPalette.muted)
                    .listRowSeparator(.hidden)
                    .listRowBackground(WhatsAppVisualDesign.background)
                }
                if let loadError {
                    Button { Task { await loadConversations() } } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "wifi.exclamationmark")
                            Text(loadError)
                            Spacer(minLength: 8)
                            Text("נסה שוב")
                                .fontWeight(.semibold)
                        }
                        .font(UltraType.preview)
                        .foregroundStyle(UltraPalette.warning)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(UltraPalette.warning.opacity(0.12), in: RoundedRectangle(cornerRadius: UltraRadius.chip, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .listRowSeparator(.hidden)
                    .listRowBackground(WhatsAppVisualDesign.background)
                }
                if !didLoad && conversations.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(0..<6, id: \.self) { _ in
                            InboxSkeletonRow()
                        }
                    }
                    .accessibilityLabel("טוען צ׳אטים")
                    .listRowSeparator(.hidden)
                    .listRowBackground(WhatsAppVisualDesign.surface)
                } else if visibleConversations.isEmpty && searchText.isEmpty {
                    InboxEmptyState(
                        title: chatFilter == .unread ? "אין הודעות שלא נקראו" : "אין צ׳אטים להצגה",
                        subtitle: chatFilter == .unread ? "הכל נקרא. שיחות חדשות יופיעו כאן." : "כשמגיעה שיחה חדשה היא תופיע כאן.",
                        systemImage: chatFilter == .unread ? "envelope.open" : "bubble.left.and.bubble.right"
                    )
                    .listRowSeparator(.hidden)
                    .listRowBackground(WhatsAppVisualDesign.background)
                } else if visibleConversations.isEmpty {
                    InboxEmptyState(
                        title: "אין תוצאות",
                        subtitle: "נסו שם, סוף מספר או מילה מההודעה.",
                        systemImage: "magnifyingglass"
                    )
                    .listRowSeparator(.hidden)
                    .listRowBackground(WhatsAppVisualDesign.background)
                }
                NavigationLink {
                    ArchivedConversationsView()
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "archivebox.fill")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(UltraPalette.accent)
                            .frame(width: 36, height: 36)
                            .background(UltraPalette.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        Text("צ׳אטים בארכיון")
                            .font(UltraType.name)
                            .foregroundStyle(UltraPalette.ink)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 4)
                }
                .listRowBackground(WhatsAppVisualDesign.surface)

                if !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    CustomerSearchResults(query: searchText.trimmingCharacters(in: .whitespacesAndNewlines))
                }
                ForEach(
                    visibleConversations,
                    id: \.compositeID
                ) { conversation in
                    NavigationLink {
                        ChatView(
                            conversation: conversation
                        )
                    } label: {
                        ProductionConversationRow(
                            conversation: conversation
                        )
                    }
                    .contextMenu {
                        Button(conversation.pinned == true ? "הסרת נעיצה" : "נעיצה") {
                            UltraHaptic.selection()
                            Task {
                                try? await APIClient.shared.conversationAction(
                                    chatJID: conversation.jid,
                                    action: "pin",
                                    value: !(conversation.pinned ?? false),
                                    accountID: conversation.accountID ?? "default"
                                )
                                await loadConversations()
                            }
                        }
                        Button(conversation.muted == true ? "ביטול השתקה" : "השתקה") {
                            UltraHaptic.selection()
                            Task {
                                try? await APIClient.shared.conversationAction(
                                    chatJID: conversation.jid,
                                    action: "mute",
                                    value: !(conversation.muted ?? false),
                                    accountID: conversation.accountID ?? "default"
                                )
                                await loadConversations()
                            }
                        }
                        Button(conversation.archived == true ? "שחזור" : "ארכיון") {
                            UltraHaptic.selection()
                            Task {
                                try? await APIClient.shared.conversationAction(
                                    chatJID: conversation.jid,
                                    action: "archive",
                                    value: !(conversation.archived ?? false),
                                    accountID: conversation.accountID ?? "default"
                                )
                                await loadConversations()
                            }
                        }
                        if !draftStore.text(accountID: conversation.accountID ?? "default", chatJID: conversation.jid).isEmpty {
                            Button("מחיקת טיוטה", role: .destructive) {
                                draftStore.clear(accountID: conversation.accountID ?? "default", chatJID: conversation.jid)
                            }
                        }
                    }
                    .listRowBackground(conversation.unread > 0 ? UltraPalette.unreadWash : WhatsAppVisualDesign.surface)
                    .listRowSeparatorTint(WhatsAppVisualDesign.border)
                    .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                    .swipeActions(
                        edge: .leading,
                        allowsFullSwipe: false
                    ) {
                        Button {
                            UltraHaptic.selection()
                            Task {
                                try? await APIClient.shared
                                    .conversationAction(
                                        chatJID: conversation.jid,
                                        action: "pin",
                                        value: !(conversation.pinned ?? false),
                                accountID: conversation.accountID ?? "default"
                                    )

                                await loadConversations()
                            }
                        } label: {
                            Label(
                                conversation.pinned == true
                                ? "הסרת נעיצה"
                                : "נעיצה",
                                systemImage: "pin.fill"
                            )
                        }
                        .tint(UltraPalette.pin)

                        Button {
                            UltraHaptic.selection()
                            Task {
                                try? await APIClient.shared
                                    .conversationAction(
                                        chatJID: conversation.jid,
                                        action: "unread",
                                        value: true,
                                accountID: conversation.accountID ?? "default"
                                    )

                                await loadConversations()
                            }
                        } label: {
                            Label(
                                "לא נקרא",
                                systemImage: "envelope.badge"
                            )
                        }
                        .tint(UltraPalette.readReceipt)
                    }
                    .swipeActions(
                        edge: .trailing,
                        allowsFullSwipe: false
                    ) {
                        Button {
                            UltraHaptic.selection()
                            Task {
                                try? await APIClient.shared
                                    .conversationAction(
                                        chatJID: conversation.jid,
                                        action: "archive",
                                        value: !(conversation.archived ?? false),
                                accountID: conversation.accountID ?? "default"
                                    )

                                await loadConversations()
                            }
                        } label: {
                            Label(
                                conversation.archived == true
                                ? "שחזור"
                                : "ארכיון",
                                systemImage: "archivebox"
                            )
                        }
                        .tint(UltraPalette.archive)

                        Button {
                            UltraHaptic.selection()
                            Task {
                                try? await APIClient.shared
                                    .conversationAction(
                                        chatJID: conversation.jid,
                                        action: "mute",
                                        value: !(conversation.muted ?? false),
                                accountID: conversation.accountID ?? "default"
                                    )

                                await loadConversations()
                            }
                        } label: {
                            Label(
                                conversation.muted == true
                                ? "ביטול השתקה"
                                : "השתקה",
                                systemImage: "speaker.slash"
                            )
                        }
                        .tint(UltraPalette.mute)
                    }
                }
            }
            .listStyle(.plain)
            .modifier(WhatsAppListStyle())
            .navigationTitle("צ׳אטים")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showNewChat = true } label: { Image(systemName: "square.and.pencil") }
                        .accessibilityLabel("צ׳אט חדש לפי מספר טלפון")
                }
                ToolbarItem(
                    placement: .topBarTrailing
                ) {
                    Menu {
                        NavigationLink { SessionsManagementView() } label: {
                            Label("חיבור וניהול WhatsApp", systemImage: "qrcode")
                        }
                        Button { showSettings = true } label: {
                            Label("הגדרות", systemImage: "gearshape")
                        }
                        Button { Task { await loadConversations() } } label: {
                            Label("רענון", systemImage: "arrow.clockwise")
                        }
                    } label: { Image(systemName: "ellipsis.circle") }

                }
            }
            .sheet(isPresented: $showNewChat) {
                NewWhatsAppChatView(conversations: conversations, initialAccount: selectedAccountID) { conversation in
                    notificationConversation = conversation
                }
            }
            .sheet(
                isPresented: $showSettings
            ) {
                SettingsView()
            }
            .navigationDestination(
                item: $notificationConversation
            ) { conversation in
                ChatView(
                    conversation: conversation
                )
            }
            .searchable(
                text: $searchText,
                prompt: "מילה בהודעה, שם או סוף מספר"
            )
            .refreshable {
                await loadConversations()
            }
            .task {
                let scope = UserWorkspace.id
                if scope != "signed-out", let stored = await FastChatArchive.shared.conversations(scope: FastChatScope.key(workspace: scope)), UserWorkspace.id == scope, conversations.isEmpty {
                    conversations = stored.rows; snapshotDate = stored.savedAt; didLoad = true
                }
                RealtimeClient.shared.start()

                await NotificationManager.shared
                    .requestPermission()

                await MainActor.run {
                    NotificationManager.shared
                        .registerForPushNotifications()
                }

                async let directoryRefresh: Void = sessions.refresh()
                await loadConversations()
                await directoryRefresh
            }
            .task(id: scenePhase) {
                guard scenePhase == .active else { return }
                await loadConversations()
                while !Task.isCancelled {
                    do { try await Task.sleep(for: .seconds(15)) } catch { return }
                    await loadConversations()
                }
            }
            .onReceive(
            backgroundRefreshPublisher
        ) { _ in
            refreshAfterBackgroundWake()
        }
        .onReceive(
                NotificationCenter.default.publisher(
                    for: .bridgeRealtimeUpdate
                )
            ) { _ in
                Task {
                    await loadConversations()
                }
            }
            .onReceive(
                NotificationCenter.default.publisher(
                    for: .bridgeIncomingMessage
                )
            ) { notification in
                guard let message =
                    notification.object
                        as? RealtimeIncomingMessage
                else {
                    return
                }

                let conversation =
                    conversations.first {
                        ($0.accountID ?? "default")
                            == message.account_id &&
                        $0.jid == message.chat_jid
                    }

                let muted =
                    conversation?.muted == true

                Task {
                    if !muted {
                        Haptics.incomingMessage()

                        let badge =
                            conversations.reduce(0) {
                                $0 + max(
                                    0,
                                    $1.unread
                                )
                            }

                        await NotificationManager.shared
                            .showIncoming(
                                message: message,
                                title:
                                    conversation?
                                        .displayName
                                    ?? "WhatsApp",
                                badge: badge
                            )
                    }

                    await loadConversations()
                }
            }
            .onReceive(
                NotificationCenter.default.publisher(
                    for:
                        .openNotificationConversation
                )
            ) { notification in
                guard
                    let info =
                        notification.userInfo,
                    let accountID =
                        info["account_id"]
                            as? String,
                    let chatJID =
                        info["chat_jid"]
                            as? String
                else {
                    return
                }

                Task {
                    if let existing = findConversation(
                        accountID: accountID,
                        chatJID: chatJID
                    ) {
                        notificationConversation = existing
                        return
                    }

                    await loadConversations()

                    notificationConversation = findConversation(
                        accountID: accountID,
                        chatJID: chatJID
                    )
                }
            }
        }
    }

    private func findConversation(
        accountID: String,
        chatJID: String
    ) -> Conversation? {
        for conversation in conversations {
            let conversationAccountID =
                conversation.accountID ?? "default"

            if conversationAccountID == accountID &&
                conversation.jid == chatJID {
                return conversation
            }
        }

        return nil
    }

    @MainActor
    private func refreshAfterBackgroundWake() {
        Task {
            await loadConversations()
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(BusinessChatFilter.allCases) { filter in
                    Button {
                        UltraHaptic.selection()
                        withAnimation(UltraMotion.gentle) { chatFilter = filter }
                    } label: {
                        Text(filter.title)
                            .font(UltraType.chip)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(chatFilter == filter ? UltraPalette.accentDeep : UltraPalette.surface, in: Capsule())
                            .foregroundStyle(chatFilter == filter ? Color.white : UltraPalette.secondary)
                            .overlay {
                                Capsule().stroke(chatFilter == filter ? Color.clear : UltraPalette.hairline, lineWidth: 1)
                            }
                    }
                    .buttonStyle(.plain)
                }
                Menu {
                    Button("כל החשבונות") {
                        UltraHaptic.selection()
                        selectedAccountID = nil
                    }
                    ForEach(sessions.sessions.keys.sorted(), id: \.self) { id in
                        Button(sessions.name(for: id)) {
                            UltraHaptic.selection()
                            selectedAccountID = id
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "person.crop.circle")
                            .font(.caption.weight(.semibold))
                        Text(selectedAccountID.map { sessions.name(for: $0) } ?? "חשבונות")
                        Image(systemName: "chevron.down").font(.caption2.weight(.bold))
                    }
                    .font(UltraType.chip)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(selectedAccountID == nil ? UltraPalette.surface : UltraPalette.accent.opacity(0.16), in: Capsule())
                    .foregroundStyle(selectedAccountID == nil ? UltraPalette.secondary : UltraPalette.accent)
                    .overlay {
                        Capsule().stroke(selectedAccountID == nil ? UltraPalette.hairline : UltraPalette.accent.opacity(0.35), lineWidth: 1)
                    }
                }
            }
        }
    }

    @MainActor
    private func loadConversations(notifyForNewMessages: Bool = false) async {
        if isRefreshing {
            refreshAgain = true
            return
        }
        let scope = UserWorkspace.id
        guard scope != "signed-out" else { return }
        guard Date().timeIntervalSince(lastRefreshStarted) >= 1 else { return }
        lastRefreshStarted = Date(); isRefreshing = true
        defer { isRefreshing = false }
        var rounds = 0
        repeat {
            rounds += 1
            refreshAgain = false
            do {
                let updated = try await APIClient.shared.fetchConversations()
                try Task.checkCancellation()
                guard UserWorkspace.id == scope else { return }
                if conversations != updated { conversations = updated }
                snapshotDate = Date()
                didLoad = true; loadError = nil
                await NotificationManager.shared.setBadgeCount(updated.reduce(0) { $0 + max(0, $1.unread) })
            } catch is CancellationError { return }
              catch {
                guard UserWorkspace.id == scope else { return }
                loadError = "לא ניתן לעדכן כרגע"
                return
            }
        } while refreshAgain && rounds < 2 && !Task.isCancelled && UserWorkspace.id == scope
    }

}

private struct ConversationRow: View {
    let conversation: Conversation

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(
                url: APIClient.shared
                    .avatarURL(
                        for: conversation.jid, accountID: conversation.accountID
                    )
            ) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()

                default:
                    ZStack {
                        Circle()
                            .fill(
                                Color.secondary
                                    .opacity(0.15)
                            )

                        Text(
                            conversation.initials
                        )
                        .font(
                            .headline
                        )
                    }
                }
            }
            .frame(
                width: 52,
                height: 52
            )
            .clipShape(
                Circle()
            )

            VStack(
                alignment: .leading,
                spacing: 4
            ) {
                HStack(spacing: 5) {
                    Text(
                        conversation.displayName
                    )
                    .font(
                        .headline
                    )
                    .lineLimit(1)

                    if conversation.pinned == true {
                        Image(
                            systemName: "pin.fill"
                        )
                        .font(
                            .caption2
                        )
                        .foregroundStyle(
                            .secondary
                        )
                    }

                    if conversation.muted == true {
                        Image(
                            systemName:
                                "speaker.slash.fill"
                        )
                        .font(
                            .caption2
                        )
                        .foregroundStyle(
                            .secondary
                        )
                    }

                    Spacer()
                }

                HStack {
                    Text(
                        conversation.lastMessage
                    )
                    .font(
                        .subheadline
                    )
                    .foregroundStyle(
                        .secondary
                    )
                    .lineLimit(1)

                    Spacer()

                    if conversation.unread > 0 {
                        Text(
                            "\(conversation.unread)"
                        )
                        .font(
                            .caption2
                                .bold()
                        )
                        .foregroundStyle(
                            .white
                        )
                        .padding(
                            .horizontal,
                            7
                        )
                        .padding(
                            .vertical,
                            3
                        )
                        .background(
                            Color.green
                        )
                        .clipShape(
                            Capsule()
                        )
                    }
                }
            }
        }
        .padding(
            .vertical,
            3
        )
    }


}

// BUILD_TRIGGER_REALTIME_FIX
