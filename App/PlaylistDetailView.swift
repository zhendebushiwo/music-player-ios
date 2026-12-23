import SwiftUI

struct PlaylistDetailView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var player: PlayerManager
    @EnvironmentObject var themeStore: ThemeStore

    let playlist: Playlist
    @State private var showPlayer = false
    @State private var showDelete = false

    private var current: Playlist? {
        store.playlists.first(where: { $0.id == playlist.id })
    }

    var body: some View {
        let theme = themeStore.theme
        VStack(spacing: 0) {
            if let p = current {
                let songs = store.playlistSongs(p)
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(p.name).font(.system(size: 24, weight: .bold))
                        Text("\(p.songIDs.count) 首").font(.system(size: 13))
                    }
                    Spacer()
                    Button(role: .destructive) {
                        showDelete = true
                    } label: {
                        Image(systemName: "trash")
                            .foregroundColor(theme.accent)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(Array(songs.enumerated()), id: \.element.id) { index, song in
                            SongRow(song: song, accent: theme.accent, onTap: {
                                player.playQueue(songs, startAt: index)
                            }, trailing: {
                                AnyView(Menu {
                                    Button("移出歌单", role: .destructive) {
                                        store.removeSong(playlistID: p.id, songID: song.id)
                                    }
                                } label: {
                                    Image(systemName: "ellipsis.circle")
                                        .foregroundColor(theme.accent)
                                })
                            })
                        }

                        let addable = store.songs.filter { !p.songIDs.contains($0.id) }
                        if !addable.isEmpty {
                            Section {
                                ForEach(addable) { song in
                                    SongRow(song: song, accent: theme.accent, onTap: {
                                        store.addSong(playlistID: p.id, songID: song.id)
                                    }, trailing: {
                                        AnyView(Button {
                                            store.addSong(playlistID: p.id, songID: song.id)
                                        } label: {
                                            Image(systemName: "plus.circle")
                                                .foregroundColor(theme.accent)
                                        })
                                    })
                                }
                            } header: {
                                Text("添加歌曲")
                                    .font(.system(size: 15, weight: .semibold))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                    .padding(20)
                }
            }
        }
        .alert("删除歌单", isPresented: $showDelete) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                store.deletePlaylist(id: playlist.id)
            }
        }
        .sheet(isPresented: $showPlayer) {
            PlayerView()
        }
    }
}
