import SwiftUI

struct RootView: View {
    @EnvironmentObject var themeStore: ThemeStore

    var body: some View {
        let theme = themeStore.theme
        TabView {
            LibraryView()
                .tabItem { Label("音乐库", systemImage: "music.note") }
            PlaylistsView()
                .tabItem { Label("歌单", systemImage: "list.bullet") }
            SettingsView()
                .tabItem { Label("我的", systemImage: "person.crop.circle") }
        }
        .tint(theme.accent)
        .background(theme.background.ignoresSafeArea())
    }
}
