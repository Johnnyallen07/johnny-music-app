import Foundation

@MainActor
final class DownloadManager: ObservableObject {
    @Published private(set) var downloadedIDs: Set<String>
    @Published private(set) var downloadingIDs: Set<String> = []
    @Published var errorMessage: String?

    private let storageKey = "downloadedTrackIDs"

    init() {
        let ids = UserDefaults.standard.stringArray(forKey: storageKey) ?? []
        downloadedIDs = Set(ids)
        try? FileManager.default.createDirectory(at: downloadsDirectory, withIntermediateDirectories: true)
    }

    func localURL(for track: MusicTrack) -> URL? {
        let url = fileURL(for: track)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    func isDownloaded(_ track: MusicTrack) -> Bool {
        localURL(for: track) != nil
    }

    func download(_ track: MusicTrack) async {
        guard !downloadingIDs.contains(track.id), let remoteURL = URL(string: track.fileUrl) else { return }
        downloadingIDs.insert(track.id)
        errorMessage = nil
        do {
            let (temporaryURL, response) = try await URLSession.shared.download(from: remoteURL)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                throw URLError(.badServerResponse)
            }
            let destination = fileURL(for: track)
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.moveItem(at: temporaryURL, to: destination)
            downloadedIDs.insert(track.id)
            persist()
        } catch {
            errorMessage = "下载失败：\(error.localizedDescription)"
        }
        downloadingIDs.remove(track.id)
    }

    func remove(_ track: MusicTrack) {
        let url = fileURL(for: track)
        try? FileManager.default.removeItem(at: url)
        downloadedIDs.remove(track.id)
        persist()
    }

    private var downloadsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("MusicDownloads", isDirectory: true)
    }

    private func fileURL(for track: MusicTrack) -> URL {
        downloadsDirectory.appendingPathComponent("\(track.id).mp3")
    }

    private func persist() {
        UserDefaults.standard.set(Array(downloadedIDs), forKey: storageKey)
    }
}
