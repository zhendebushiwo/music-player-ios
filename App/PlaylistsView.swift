import SwiftUI

struct PlaylistsView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var themeStore: ThemeStore

    @State private var showNew = false
    @State private var newName = ""
    @State private var detail: Playlist?

    var body: some View {
        let theme = themeStore.theme
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    Text("歌单")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(theme.primary)
                    Spacer()
                    Button {
                        newName = ""
                        showNew = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(theme.accent)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                if store.playlists.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "list.bullet")
                            .font(.system(size: 40))
                            .foregroundColor(theme.secondary)
                        Text("创建你的第一个歌单")
                            .font(.system(size: 14))
                            .foregroundColor(theme.secondary)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(store.playlists) { p in
                                Button {
                                    detail = p
                                } label: {
                                    HStack(spacing: 14) {
                                        ArtworkView(title: p.name, accent: theme.accent, size: 56)
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(p.name).font(.system(size: 16, weight: .semibold))
                                            Text("\(p.songIDs.count) 首")
                                                .font(.system(size: 13))
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(theme.secondary)
                                    }
                                }
                                .foregroundColor(theme.primary)
                                .glassPanel(theme: theme, radius: 20)
                            }
                        }
                        .padding(20)
                    }
                }
            }
        }
        .alert("新建歌单", isPresented: $showNew) {
            TextField("歌单名称", text: $newName)
            Button("取消", role: .cancel) {}
            Button("创建") {
                let name = newName.trimmingCharacters(in: .whitespaces)
                if !name.isEmpty { store.createPlaylist(name: name) }
            }
        }
        .navigationDestination(item: $detail) { p in
            PlaylistDetailView(playlist: p)
        }
    }
}
