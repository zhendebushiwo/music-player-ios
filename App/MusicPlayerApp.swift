import SwiftUI

@main
struct MusicPlayerApp: App {
    @StateObject private var store = Store()
    @StateObject private var themeStore = ThemeStore()
    @StateObject private var player = PlayerManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(themeStore)
                .environmentObject(player)
                .onAppear { player.store = store }
        }
    }
}
