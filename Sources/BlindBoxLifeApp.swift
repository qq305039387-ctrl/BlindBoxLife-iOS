import SwiftUI

@main
struct BlindBoxLifeApp: App {
    @StateObject private var store = BlindBoxStore()
    @State private var selectedTab = 0
    @State private var showDailySplash = false

    var body: some Scene {
        WindowGroup {
            TabView(selection: $selectedTab) {
                HomeBoxView(selectedTab: $selectedTab)
                    .tabItem { Label("启封", systemImage: "gift.fill") }
                    .tag(0)

                SocialSyncHubView(selectedTab: $selectedTab)
                    .tabItem { Label("同频", systemImage: "person.2.fill") }
                    .tag(1)

                CollectionHubView()
                    .tabItem { Label("典藏", systemImage: "square.grid.2x2.fill") }
                    .tag(2)
            }
            .tint(store.themeMode.cinnabar)
            .preferredColorScheme(store.themeMode.colorScheme)
            .environmentObject(store)
            .onAppear {
                if store.shouldShowDailyAlmanacSplash {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        showDailySplash = true
                    }
                }
            }
            .sheet(isPresented: $showDailySplash, onDismiss: {
                store.markDailyAlmanacSplashShown()
            }) {
                AlmanacFortuneView()
                    .environmentObject(store)
            }
        }
    }
}
