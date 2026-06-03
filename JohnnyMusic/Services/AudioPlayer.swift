import AVFoundation
import Foundation

@MainActor
final class AudioPlayer: ObservableObject {
    @Published private(set) var currentTrack: MusicTrack?
    @Published private(set) var isPlaying = false
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0

    private let player = AVPlayer()
    private var timeObserver: Any?
    private var queue: [MusicTrack] = []
    private weak var downloads: DownloadManager?

    init() {
        configureAudioSession()
        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.5, preferredTimescale: 600),
            queue: .main
        ) { [weak self] time in
            Task { @MainActor in
                self?.currentTime = time.seconds.isFinite ? time.seconds : 0
                self?.duration = self?.player.currentItem?.duration.seconds ?? self?.duration ?? 0
            }
        }
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(itemDidFinish),
            name: .AVPlayerItemDidPlayToEndTime,
            object: nil
        )
    }

    deinit {
        if let timeObserver {
            player.removeTimeObserver(timeObserver)
        }
        NotificationCenter.default.removeObserver(self)
    }

    func play(_ track: MusicTrack, in tracks: [MusicTrack], downloads: DownloadManager) {
        queue = tracks
        self.downloads = downloads
        if currentTrack?.id == track.id {
            toggle()
            return
        }

        let url = downloads.localURL(for: track) ?? URL(string: track.fileUrl)
        guard let url else { return }
        currentTrack = track
        currentTime = 0
        duration = TimeInterval(track.duration)
        player.replaceCurrentItem(with: AVPlayerItem(url: url))
        player.play()
        isPlaying = true

        Task {
            await MusicAPI().incrementPlayCount(trackID: track.id)
        }
    }

    func toggle() {
        if isPlaying {
            player.pause()
        } else {
            player.play()
        }
        isPlaying.toggle()
    }

    func seek(to seconds: TimeInterval) {
        player.seek(to: CMTime(seconds: seconds, preferredTimescale: 600))
    }

    func playNext(downloads: DownloadManager) {
        guard let currentTrack, let index = queue.firstIndex(of: currentTrack), !queue.isEmpty else { return }
        let next = queue[(index + 1) % queue.count]
        play(next, in: queue, downloads: downloads)
    }

    func playPrevious(downloads: DownloadManager) {
        guard let currentTrack, let index = queue.firstIndex(of: currentTrack), !queue.isEmpty else { return }
        let previous = queue[(index - 1 + queue.count) % queue.count]
        play(previous, in: queue, downloads: downloads)
    }

    @objc private func itemDidFinish() {
        Task { @MainActor in
            guard !queue.isEmpty else { return }
            if let currentTrack, let index = queue.firstIndex(of: currentTrack) {
                let next = queue[(index + 1) % queue.count]
                if let url = downloads?.localURL(for: next) ?? URL(string: next.fileUrl) {
                    self.currentTrack = next
                    self.currentTime = 0
                    self.duration = TimeInterval(next.duration)
                    self.player.replaceCurrentItem(with: AVPlayerItem(url: url))
                    self.player.play()
                    self.isPlaying = true
                }
            }
        }
    }

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Audio session setup failed: \(error)")
        }
    }
}
