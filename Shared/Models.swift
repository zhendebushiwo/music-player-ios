import Foundation

struct Song: Identifiable, Codable, Hashable {
    let id: String
    var title: String
    var artist: String
    var album: String
    var fileName: String
    var duration: Double
    var lyricText: String?
    var addedAt: Date
}

struct Playlist: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var songIDs: [String]
    var createdAt: Date
}

struct Library: Codable {
    var songs: [Song]
    var playlists: [Playlist]
}

enum AudioFormat {
    static let extensions: Set<String> = [
        "mp3", "m4a", "aac", "wav", "flac", "caf", "aif", "aiff"
    ]

    static func `is`(_ fileName: String) -> Bool {
        let ext = (fileName as NSString).pathExtension.lowercased()
        return extensions.contains(ext)
    }
}

func formatTime(_ sec: Double) -> String {
    let s = max(0, Int(sec))
    return String(format: "%02d:%02d", s / 60, s % 60)
}
