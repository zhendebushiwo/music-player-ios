import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var player: PlayerManager
    @EnvironmentObject var themeStore: ThemeStore

    @State private var showPlayer = false
    @State private var showImport = false

    var body: some View {
        let theme = themeStore.theme
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    Text("音乐库")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(theme.primary)
                    Spacer()
                    Button {
                        showImport = true
                    } label: {
                        Image(systemName: "folder.badge.plus")
                            .font(.system(size: 20))
                            .foregroundColor(theme.accent)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(theme.secondary)
                    TextField("搜索歌曲、歌手", text: $store.searchText)
                        .foregroundColor(theme.primary)
                }
                .padding(14)
                .background(theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.horizontal, 20)
                .padding(.top, 12)

                if store.filteredSongs.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "music.note.list")
                            .font(.system(size: 40))
                            .foregroundColor(theme.secondary)
                        Text("还没有歌曲，点右上角导入本地音乐")
                            .font(.system(size: 14))
                            .foregroundColor(theme.secondary)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(Array(store.filteredSongs.enumerated()), id: \.element.id) { index, song in
                                SongRow(song: song, accent: theme.accent, onTap: {
                                    player.playQueue(store.filteredSongs, startAt: index)
                                }, trailing: {
                                    AnyView(Menu {
                                        ForEach(store.playlists) { p in
                                            Button(p.name) {
                                                store.addSong(playlistID: p.id, songID: song.id)
                                            }
                                        }
                                    } label: {
                                        Image(systemName: "plus.circle")
                                            .foregroundColor(theme.accent)
                                    })
                                })
                            }
                        }
                        .padding(20)
                    }
                }

                VStack {
                    MiniPlayerBar(showPlayer: $showPlayer)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
        }
        .fileImporter(isPresented: $showImport, allowedContentTypes: [.audio, .item], allowsMultipleSelection: true) { result in
            if let urls = try? result.get() {
                store.importURLs(urls)
            }
        }
        .sheet(isPresented: $showPlayer) {
            PlayerView()
        }
    }
}
