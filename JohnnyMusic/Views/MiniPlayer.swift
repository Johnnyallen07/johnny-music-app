import SwiftUI

struct MiniPlayer: View {
    @EnvironmentObject private var player: AudioPlayer
    @EnvironmentObject private var downloads: DownloadManager

    private var progress: Double {
        let duration = player.duration > 0 ? player.duration : TimeInterval(player.currentTrack?.duration ?? 0)
        guard duration > 0 else { return 0 }
        return min(max(player.currentTime / duration, 0), 1)
    }

    var body: some View {
        if let track = player.currentTrack {
            VStack(spacing: 10) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(track.title)
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                        Text(track.displayArtist)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }

                    Spacer()

                    Button {
                        player.playPrevious(downloads: downloads)
                    } label: {
                        Image(systemName: "backward.fill")
                    }

                    Button {
                        player.toggle()
                    } label: {
                        Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 34))
                    }

                    Button {
                        player.playNext(downloads: downloads)
                    } label: {
                        Image(systemName: "forward.fill")
                    }
                }

                HStack(spacing: 8) {
                    Text(MusicTrack.formatDuration(player.currentTime))
                    Slider(value: Binding(
                        get: { progress },
                        set: { value in
                            let duration = player.duration > 0 ? player.duration : TimeInterval(track.duration)
                            player.seek(to: value * duration)
                        }
                    ))
                    Text(MusicTrack.formatDuration(player.duration > 0 ? player.duration : TimeInterval(track.duration)))
                }
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
            }
            .padding(12)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
        }
    }
}
