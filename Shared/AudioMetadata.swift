import AVFoundation

struct AudioMeta {
    var title: String
    var artist: String
    var album: String
    var artwork: Data?
}

enum AudioMetadata {
    static func read(url: URL) -> AudioMeta {
        let asset = AVAsset(url: url)
        var title = ""
        var artist = ""
        var album = ""
        var artwork: Data?

        for item in asset.metadata {
            let key = item.commonKey?.rawValue
            switch key {
            case AVMetadataKey.commonKeyTitle.rawValue:
                title = item.value as? String ?? ""
            case AVMetadataKey.commonKeyArtist.rawValue:
                artist = item.value as? String ?? ""
            case AVMetadataKey.commonKeyAlbumName.rawValue:
                album = item.value as? String ?? ""
            case AVMetadataKey.commonKeyArtwork.rawValue:
                artwork = item.value as? Data
            default:
                break
            }
        }
        return AudioMeta(title: title, artist: artist, album: album, artwork: artwork)
    }
}
