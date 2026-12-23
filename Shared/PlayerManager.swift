import AVFoundation
import Foundation
import MediaPlayer

final class PlayerManager: ObservableObject {
    enum RepeatMode: Equatable { case off, all, one }

    @Published var queue: [Song] = []
    @Published var currentIndex: Int?
    @Published var isPlaying = false
    @Published var currentTime: Double = 0
    @Published var duration: Double = 0
    @Published var repeatMode: RepeatMode = .off
    @Published var shuffle = false

    weak var store: Store?

    private let player = AVPlayer()
    private var timeObserver: Any?
    private var finishObserver: NSObjectProtocol?

    var currentSong: Song? {
        guard let i = currentIndex, queue.indices.contains(i) else { return nil }
        return queue[i]
    }

    var lyricLines: [LyricLine] {
        guard let raw = currentSong?.lyricText else { return [] }
        return LrcParser.parse(raw)
    }

    var currentLyricIndex: Int {
        let lines = lyricLines
        guard !lines.isEmpty else { return -1 }
        var last = -1
        for (i, line) in lines.enumerated() {
            if line.time <= currentTime + 0.15 { last = i } else { break }
        }
        return last
    }

    init() {
        setupAudioSession()
        observeFinish()
        addPeriodicObserver()
    }

    deinit {
        if let timeObserver = timeObserver { player.removeTimeObserver(timeObserver) }
        if let finishObserver = finishObserver {
            NotificationCenter.default.removeObserver(finishObserver)
        }
    }

    // MARK: - 播放控制

    func playQueue(_ songs: [Song], startAt: Int) {
        queue = songs
        currentIndex = startAt
        loadCurrent()
        player.play()
        isPlaying = true
    }

    func toggle() {
        if isPlaying {
            player.pause()
        } else {
            player.play()
        }
        isPlaying.toggle()
    }

    func next(auto: Bool = false) {
        guard !queue.isEmpty, let i = currentIndex else { return }
        if shuffle {
            currentIndex = Int.random(in: 0..<queue.count)
        } else if i < queue.count - 1 {
            currentIndex = i + 1
        } else if repeatMode == .all || !auto {
            currentIndex = 0
        } else {
            player.pause()
            isPlaying = false
            return
        }
        loadCurrent()
        player.play()
        isPlaying = true
    }

    func previous() {
        guard let i = currentIndex, !queue.isEmpty else { return }
        if i > 0 {
            currentIndex = i - 1
        } else {
            currentIndex = queue.count - 1
        }
        loadCurrent()
        player.play()
        isPlaying = true
    }

    func seek(to sec: Double) {
        player.seek(to: CMTime(seconds: sec, preferredTimescale: 1000))
        currentTime = sec
    }

    func cycleRepeat() {
        switch repeatMode {
        case .off: repeatMode = .all
        case .all: repeatMode = .one
        case .one: repeatMode = .off
        }
    }

    // MARK: - 内部

    private func loadCurrent() {
        guard let song = currentSong, let store = store else { return }
        let url = store.audioURL(song)
        let item = AVPlayerItem(url: url)
        player.replaceCurrentItem(with: item)
        currentTime = 0
        updateNowPlaying()
    }

    private func handleFinish() {
        switch repeatMode {
        case .one:
            seek(to: 0)
            player.play()
        case .all, .off:
            next(auto: true)
        }
    }

    private func addPeriodicObserver() {
        timeObserver = player.addPeriodicTimeObserver(forInterval: CMTime(value: 1, timescale: 10), queue: .main) { [weak self] t in
            guard let self = self else { return }
            self.currentTime = CMTimeGetSeconds(t)
            if let item = self.player.currentItem, item.duration.isValid {
                self.duration = CMTimeGetSeconds(item.duration)
            }
        }
    }

    private func observeFinish() {
        finishObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime, object: nil, queue: .main
        ) { [weak self] _ in
            self?.handleFinish()
        }
    }

    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch { }
    }

    private func updateNowPlaying() {
        guard let song = currentSong else { return }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: song.title,
            MPMediaItemPropertyArtist: song.artist,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime
        ]
        if duration > 0 {
            info[MPMediaItemPropertyPlaybackDuration] = duration
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }
}
