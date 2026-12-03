import SwiftUI

struct EmptyInboxView: View {
    let searching: Bool

    var body: some View {
        InboxEmptyState(
            title: searching ? "אין תוצאות" : "אין צ׳אטים להצגה",
            subtitle: searching
                ? "נסו שם, מספר, הערה או תווית."
                : "שיחות חדשות יופיעו כאן.",
            systemImage: searching ? "magnifyingglass" : "bubble.left.and.bubble.right"
        )
    }
}
