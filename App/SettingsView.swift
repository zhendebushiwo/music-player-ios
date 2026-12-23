import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var themeStore: ThemeStore
    @EnvironmentObject var store: Store

    @State private var showTheme = false

    var body: some View {
        let theme = themeStore.theme
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Text("我的")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(theme.primary)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                Button {
                    showTheme = true
                } label: {
                    HStack(spacing: 14) {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(theme.background)
                            .frame(width: 56, height: 56)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("外观主题")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(theme.primary)
                            Text(theme.name)
                                .font(.system(size: 13))
                                .foregroundColor(theme.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(theme.secondary)
                    }
                    .padding(16)
                    .background(theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
                .padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 10) {
                    Text("本地导入说明")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.primary)
                    Text("• 音乐文件：MP3 / M4A / AAC / WAV / FLAC 等格式，在音乐库页右上角导入。")
                        .font(.system(size: 13))
                        .foregroundColor(theme.secondary)
                    Text("• 歌词文件：与歌曲同名的 .lrc，导入后自动匹配；点歌词可跳转播放位置。")
                        .font(.system(size: 13))
                        .foregroundColor(theme.secondary)
                }
                .padding(16)
                .background(theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 10) {
                    Text("关于")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(theme.primary)
                    Text("本地音乐 v1.0：纯本地播放器，歌曲、歌单与歌词均保存在本机，不联网、不上传。")
                        .font(.system(size: 13))
                        .foregroundColor(theme.secondary)
                    Text("共收录 \(store.songs.count) 首歌曲 · \(store.playlists.count) 个歌单")
                        .font(.system(size: 13))
                        .foregroundColor(theme.secondary)
                }
                .padding(16)
                .background(theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 24)
        }
        .sheet(isPresented: $showTheme) {
            NavigationStack {
                ThemePickerView()
            }
        }
    }
}
