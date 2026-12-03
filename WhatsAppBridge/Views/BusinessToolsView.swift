import SwiftUI

struct BusinessToolsView: View {
    var body: some View {
        NavigationStack {
            List {

                Section("WhatsApp") {
                    NavigationLink {
                        WhatsAppAccountsView()
                    } label: {
                        Label(
                            "חשבונות WhatsApp",
                            systemImage:
                                "qrcode"
                        )
                    }
                }

                Section("תפוצות ואוטומציה") {
                    NavigationLink { CustomerAutomationCenter() } label: {
                        Label("מרכז תפוצות", systemImage: "paperplane.fill")
                    }
                    NavigationLink { AutomationAudienceView(source: "stale") } label: {
                        Label("לקוחות שלא דיברו לאחרונה", systemImage: "clock.arrow.circlepath")
                    }
                    NavigationLink { CustomerAutomationSettingsView() } label: {
                        Label("מענה AI ללקוח חדש", systemImage: "sparkles")
                    }
                }

                Section("ULTRA-SAP מדיה ושליחה") {
                    NavigationLink { UltraMediaLibrary() } label: { Label("גלריה מכל המספרים", systemImage: "photo.on.rectangle") }
                    NavigationLink { UltraOutboxView() } label: { Label("תור שליחה ובדיקת מצב", systemImage: "tray.and.arrow.up") }
                }
                Section("הודעות") {
                    NavigationLink {
                        QuickRepliesView()
                    } label: {
                        Label(
                            "תשובות מהירות",
                            systemImage:
                                "text.bubble.fill"
                        )
                    }

                    NavigationLink {
                        GreetingMessageView()
                    } label: {
                        Label(
                            "הודעת פתיחה",
                            systemImage:
                                "hand.wave.fill"
                        )
                    }

                    NavigationLink {
                        AwayMessageView()
                    } label: {
                        Label(
                            "הודעת היעדרות",
                            systemImage:
                                "moon.fill"
                        )
                    }
                }

                Section("לקוחות") {
                    NavigationLink { UltraCustomerMatchesView() } label: { Label("חפש לקוח בכל החשבונות", systemImage: "magnifyingglass") }
                    NavigationLink {
                        CustomersView()
                    } label: {
                        Label(
                            "ניהול לקוחות",
                            systemImage:
                                "person.2.fill"
                        )
                    }
                }

                Section("מכירה") {
                    NavigationLink {
                        CatalogView()
                    } label: {
                        Label(
                            "קטלוג",
                            systemImage:
                                "bag.fill"
                        )
                    }
                }

                Section("בהמשך") {
                    Label(
                        "פרופיל עסקי",
                        systemImage: "storefront"
                    )

                    Label(
                        "סטטיסטיקה",
                        systemImage: "chart.bar.fill"
                    )

                    Label(
                        "רשימות לקוחות",
                        systemImage:
                            "person.3.sequence.fill"
                    )
                }
            }
            .modifier(WhatsAppListStyle())
            .navigationTitle("כלים")
        }
    }
}
