import SwiftUI

@main
struct BlindBoxLifeApp: App {
    @StateObject private var store = BlindBoxStore()
    @State private var selectedTab = 0

    var body: some Scene {
        WindowGroup {
            TabView(selection: $selectedTab) {
                HomeBoxView(selectedTab: $selectedTab)
                    .tabItem { Label("启封", systemImage: "gift.fill") }
                    .tag(0)

                CompanionStudioView()
                    .tabItem { Label("3D神龛", systemImage: "cube.fill") }
                    .tag(1)

                ActiveContractView(selectedTab: $selectedTab)
                    .tabItem { Label("契约", systemImage: "flame.fill") }
                    .tag(2)

                PenaltyArenaView()
                    .tabItem { Label("受罚", systemImage: "dial.high.fill") }
                    .tag(3)

                CabinetView()
                    .tabItem { Label("展柜", systemImage: "square.grid.2x2.fill") }
                    .tag(4)
            }
            .tint(store.themeMode.cinnabar)
            .preferredColorScheme(store.themeMode.colorScheme)
            .environmentObject(store)
        }
    }
}
