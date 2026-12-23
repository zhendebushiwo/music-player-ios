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
        .background {
            ZStack {
                theme.background
                Circle()
                    .fill(theme.accent.opacity(0.22))
                    .frame(width: 300, height: 300)
                    .blur(radius: 90)
                    .offset(x: -140, y: -260)
                Circle()
                    .fill(theme.accent.opacity(0.14))
                    .frame(width: 280, height: 280)
                    .blur(radius: 90)
                    .offset(x: 150, y: 240)
            }
            .ignoresSafeArea()
        }
    }
}
