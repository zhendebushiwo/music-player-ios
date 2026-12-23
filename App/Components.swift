import SwiftUI

// MARK: - 玻璃面板（iOS 27 液态玻璃质感）

struct GlassPanel: ViewModifier {
    let theme: PlayerTheme
    var corner: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: corner, style: .continuous)
                            .fill(theme.card.opacity(0.32))
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: corner, style: .continuous)
                            .strokeBorder(
                                LinearGradient(colors: [Color.white.opacity(0.5), Color.white.opacity(0.08)],
                                               startPoint: .top, endPoint: .bottom),
                                lineWidth: 1)
                    }
            }
            .shadow(color: Color.black.opacity(0.12), radius: 16, y: 8)
    }
}

extension View {
    func glassPanel(theme: PlayerTheme, radius: CGFloat = 20) -> some View {
        modifier(GlassPanel(theme: theme, corner: radius))
    }
}

// MARK: - 封面（渐变字母）

struct ArtworkView: View {
    let title: String
    let accent: Color
    var size: CGFloat = 56

    var body: some View {
        ZStack {
            LinearGradient(colors: [accent, accent.opacity(0.55)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            Text(String(title.first ?? "♪"))
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundColor(.white)
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
    }
}

// MARK: - 歌曲行

struct SongRow: View {
    let song: Song
    let accent: Color
    let onTap: () -> Void
    let trailing: () -> AnyView

    var body: some View {
        HStack(spacing: 14) {
            ArtworkView(title: song.title, accent: accent, size: 52)
            VStack(alignment: .leading, spacing: 4) {
                Text(song.title)
                    .font(.system(size: 16, weight: .semibold))
                    .lineLimit(1)
                Text(song.artist)
                    .font(.system(size: 13))
                    .lineLimit(1)
            }
            Spacer()
            Text(formatTime(song.duration))
                .font(.system(size: 13))
                .opacity(0.7)
            trailing()
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }
}

// MARK: - 迷你播放条

struct MiniPlayerBar: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var player: PlayerManager
    @EnvironmentObject var themeStore: ThemeStore
    @Binding var showPlayer: Bool

    var body: some View {
        if let song = player.currentSong {
            let theme = themeStore.theme
            Button {
                showPlayer = true
            } label: {
                HStack(spacing: 12) {
                    ArtworkView(title: song.title, accent: theme.accent, size: 46)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(song.title).font(.system(size: 15, weight: .semibold)).lineLimit(1)
                        Text(song.artist).font(.system(size: 12)).lineLimit(1)
                    }
                    Spacer()
                    Button {
                        player.toggle()
                    } label: {
                        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 18))
                            .foregroundColor(theme.accent)
                    }
                    Button {
                        player.next()
                    } label: {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 16))
                            .foregroundColor(theme.accent)
                    }
                }
                .padding(14)
                .glassPanel(theme: theme, radius: 20)
            }
        }
    }
}
