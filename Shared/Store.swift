import Foundation
import AVFoundation

final class Store: ObservableObject {
    @Published var songs: [Song] = []
    @Published var playlists: [Playlist] = []
    @Published var searchText: String = ""

    static let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    static let songsDir = docs.appendingPathComponent("Songs")
    static let lyricsDir = docs.appendingPathComponent("Lyrics")
    static let storeFile = docs.appendingPathComponent("library.json")

    init() {
        try? FileManager.default.createDirectory(at: Self.songsDir, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: Self.lyricsDir, withIntermediateDirectories: true)
        load()
        reconcileFiles()
    }

    // MARK: - 持久化

    private func load() {
        guard let data = try? Data(contentsOf: Self.storeFile),
              let lib = try? JSONDecoder().decode(Library.self, from: data) else { return }
        songs = lib.songs
        playlists = lib.playlists
    }

    private func save() {
        let lib = Library(songs: songs, playlists: playlists)
        if let data = try? JSONEncoder().encode(lib) {
            try? data.write(to: Self.storeFile)
        }
    }

    // MARK: - 导入

    func importURLs(_ urls: [URL]) {
        let fm = FileManager.default
        for url in urls {
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }

            let ext = (url.lastPathComponent as NSString).pathExtension.lowercased()
            if ext == "lrc" {
                let dest = Self.lyricsDir.appendingPathComponent(uniqueName(url.lastPathComponent, in: Self.lyricsDir))
                do {
                    if fm.fileExists(atPath: dest.path) { try fm.removeItem(at: dest) }
                    try fm.copyItem(at: url, to: dest)
                } catch { continue }
                continue
            }

            guard AudioFormat.is(url.lastPathComponent) else { continue }
            let destName = uniqueName(url.lastPathComponent, in: Self.songsDir)
            let dest = Self.songsDir.appendingPathComponent(destName)
            do {
                if fm.fileExists(atPath: dest.path) { try fm.removeItem(at: dest) }
                try fm.copyItem(at: url, to: dest)
            } catch { continue }

            let meta = AudioMetadata.read(url: dest)
            let duration = durationOf(dest)
            let lyric = readLyric(basedOn: destName)
            let base = (destName as NSString).deletingPathExtension
            let song = Song(
                id: UUID().uuidString,
                title: meta.title.isEmpty ? base : meta.title,
                artist: meta.artist.isEmpty ? "未知歌手" : meta.artist,
                album: meta.album.isEmpty ? "本地音乐" : meta.album,
                fileName: destName,
                duration: duration,
                lyricText: lyric,
                addedAt: Date()
            )
            songs.append(song)
        }
        save()
    }

    /// 重新扫描磁盘上已有音频，补齐或清理元数据
    private func reconcileFiles() {
        let fm = FileManager.default
        guard let onDisk = try? fm.contentsOfDirectory(at: Self.songsDir, includingPropertiesForKeys: nil) else { return }
        let onDiskNames = Set(onDisk.map { $0.lastPathComponent })
        let knownNames = Set(songs.map { $0.fileName })

        for file in onDisk {
            guard AudioFormat.is(file.lastPathComponent), !knownNames.contains(file.lastPathComponent) else { continue }
            let meta = AudioMetadata.read(url: file)
            let base = (file.lastPathComponent as NSString).deletingPathExtension
            let song = Song(
                id: UUID().uuidString,
                title: meta.title.isEmpty ? base : meta.title,
                artist: meta.artist.isEmpty ? "未知歌手" : meta.artist,
                album: meta.album.isEmpty ? "本地音乐" : meta.album,
                fileName: file.lastPathComponent,
                duration: durationOf(file),
                lyricText: readLyric(basedOn: file.lastPathComponent),
                addedAt: Date()
            )
            songs.append(song)
        }

        songs = songs.filter { onDiskNames.contains($0.fileName) }
        save()
    }

    // MARK: - 查询

    var filteredSongs: [Song] {
        if searchText.isEmpty { return songs }
        return songs.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.artist.localizedCaseInsensitiveContains(searchText)
        }
    }

    func song(id: String?) -> Song? {
        guard let id = id else { return nil }
        return songs.first(where: { $0.id == id })
    }

    func playlistSongs(_ playlist: Playlist) -> [Song] {
        playlist.songIDs.compactMap { song(id: $0) }
    }

    func audioURL(_ song: Song) -> URL {
        Self.songsDir.appendingPathComponent(song.fileName)
    }

    // MARK: - 歌单操作

    func createPlaylist(name: String) {
        let p = Playlist(id: UUID().uuidString, name: name, songIDs: [], createdAt: Date())
        playlists.append(p)
        save()
    }

    func renamePlaylist(id: String, name: String) {
        guard let i = playlists.firstIndex(where: { $0.id == id }) else { return }
        playlists[i].name = name
        save()
    }

    func deletePlaylist(id: String) {
        playlists.removeAll { $0.id == id }
        save()
    }

    func addSong(playlistID: String, songID: String) {
        guard let i = playlists.firstIndex(where: { $0.id == playlistID }) else { return }
        if !playlists[i].songIDs.contains(songID) {
            playlists[i].songIDs.append(songID)
            save()
        }
    }

    func removeSong(playlistID: String, songID: String) {
        guard let i = playlists.firstIndex(where: { $0.id == playlistID }) else { return }
        playlists[i].songIDs.removeAll { $0 == songID }
        save()
    }

    func deleteSong(id: String) {
        guard let song = song(id: id) else { return }
        let fm = FileManager.default
        try? fm.removeItem(at: Self.songsDir.appendingPathComponent(song.fileName))
        songs.removeAll { $0.id == id }
        for i in playlists.indices {
            playlists[i].songIDs.removeAll { $0 == id }
        }
        save()
    }

    // MARK: - 内部工具

    private func durationOf(_ url: URL) -> Double {
        let player = AVPlayer(url: url)
        guard let item = player.currentItem else { return 0 }
        let d = item.duration
        guard d.isValid else { return 0 }
        let sec = CMTimeGetSeconds(d)
        return sec.isNaN ? 0 : sec
    }

    private func readLyric(basedOn fileName: String) -> String? {
        let base = (fileName as NSString).deletingPathExtension
        let lrc = Self.lyricsDir.appendingPathComponent(base + ".lrc")
        guard FileManager.default.fileExists(atPath: lrc.path),
              let text = try? String(contentsOf: lrc, encoding: .utf8) else { return nil }
        return text.isEmpty ? nil : text
    }

    private func uniqueName(_ name: String, in dir: URL) -> String {
        let fm = FileManager.default
        var candidate = name
        var i = 2
        while fm.fileExists(atPath: dir.appendingPathComponent(candidate).path) {
            let ext = (name as NSString).pathExtension
            let base = (name as NSString).deletingPathExtension
            candidate = ext.isEmpty ? "\(base)-\(i)" : "\(base)-\(i).\(ext)"
            i += 1
        }
        return candidate
    }
}
