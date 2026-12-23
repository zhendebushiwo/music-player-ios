import SwiftUI

struct PlayerView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var player: PlayerManager
    @EnvironmentObject var themeStore: ThemeStore
    @Environment(\.dismiss) private var dismiss

    @State private var showTheme = false

    var body: some View {
        let theme = themeStore.theme
        ScrollView {
            VStack(spacing: 22) {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 20))
                            .foregroundColor(theme.primary)
                    }
                    Spacer()
                    Text("正在播放")
                        .font(.system(size: 15, weight: .semibold))
                    Spacer()
                    Button {
                        showTheme = true
                    } label: {
                        Image(systemName: "paintpalette")
                            .font(.system(size: 18))
                            .foregroundColor(theme.primary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)

                if let song = player.currentSong {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(colors: [theme.accent, theme.accent.opacity(0.45)],
                                                startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 220, height: 220)
                        Text(String(song.title.first ?? "♪"))
                            .font(.system(size: 76, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .shadow(color: theme.accent.opacity(0.35), radius: 28, y: 16)

                    VStack(spacing: 6) {
                        Text(song.title)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(theme.primary)
                            .multilineTextAlignment(.center)
                        Text(song.artist)
                            .font(.system(size: 15))
                            .foregroundColor(theme.secondary)
                    }

                    VStack(spacing: 8) {
                        Slider(value: Binding(get: { player.currentTime }, set: { player.seek(to: $0) }),
                               in: 0...max(player.duration, 0.1))
                            .tint(theme.accent)
                        HStack {
                            Text(formatTime(player.currentTime))
                            Spacer()
                            Text(formatTime(player.duration))
                        }
                        .font(.system(size: 12))
                        .foregroundColor(theme.secondary)
                    }
                    .padding(.horizontal, 20)

                    HStack(spacing: 26) {
                        Button { player.shuffle.toggle() } label: {
                            Image(systemName: "shuffle")
                                .font(.system(size: 17))
                                .foregroundColor(player.shuffle ? theme.accent : theme.secondary)
                        }
                        Button { player.previous() } label: {
                            Image(systemName: "backward.fill")
                                .font(.system(size: 24))
                                .foregroundColor(theme.primary)
                        }
                        Button { player.toggle() } label: {
                            ZStack {
                                Circle()
                                    .fill(theme.accent)
                                    .frame(width: 68, height: 68)
                                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                                    .font(.system(size: 26))
                                    .foregroundColor(.white)
                            }
                        }
                        Button { player.next() } label: {
                            Image(systemName: "forward.fill")
                                .font(.system(size: 24))
                                .foregroundColor(theme.primary)
                        }
                        Button { player.cycleRepeat() } label: {
                            Image(systemName: repeatIcon)
                                .font(.system(size: 17))
                                .foregroundColor(theme.secondary)
                        }
                    }
                    .padding(.horizontal, 20)

                    lyricSection(theme: theme)
                }
            }
            .padding(.bottom, 24)
        }
        .sheet(isPresented: $showTheme) {
            NavigationStack {
                ThemePickerView()
            }
        }
    }

    private var repeatIcon: String {
        switch player.repeatMode {
        case .off: return "repeat"
        case .all: return "repeat"
        case .one: return "repeat.1"
        }
    }

    private func lyricSection(theme: PlayerTheme) -> some View {
        let lines = player.lyricLines
        return VStack(alignment: .leading, spacing: 12) {
            Text("歌词")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(theme.primary)
                .padding(.horizontal, 20)

            if lines.isEmpty {
                Text("暂无歌词，可在文件中导入与歌曲同名的 .lrc 文件")
                    .font(.system(size: 13))
                    .foregroundColor(theme.secondary)
                    .padding(.horizontal, 20)
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 18) {
                            ForEach(Array(lines.enumerated()), id: \.element.id) { idx, line in
                                Text(line.text.isEmpty ? "♪" : line.text)
                                    .font(.system(size: idx == player.currentLyricIndex ? 17 : 14))
                                    .foregroundColor(idx == player.currentLyricIndex ? theme.accent : theme.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 20)
                                    .onTapGesture { player.seek(to: line.time) }
                            }
                        }
                        .padding(.vertical, 16)
                    }
                    .frame(height: 260)
                    .glassPanel(theme: theme, radius: 20)
                    .onChange(of: player.currentLyricIndex) { _, idx in
                        if idx >= 0, lines.indices.contains(idx) {
                            proxy.scrollTo(lines[idx].id, anchor: .center)
                        }
                    }
                }
            }
        }
    }
}
