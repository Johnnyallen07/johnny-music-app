import Foundation

struct MusicTrack: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let musician: String
    let performer: String
    let category: String
    let series: String?
    let duration: Int
    let fileKey: String?
    let fileUrl: String
    let fileSize: Int?
    let coverUrl: String?
    let order: Int?
    let playCount: Int?
    let createdAt: String?
    let updatedAt: String?

    var displayArtist: String {
        performer.isEmpty ? musician : performer
    }

    var subtitle: String {
        var parts = [String]()
        if !musician.isEmpty { parts.append(musician) }
        if !category.isEmpty { parts.append(category) }
        return parts.joined(separator: " · ")
    }

    var durationText: String {
        Self.formatDuration(TimeInterval(duration))
    }

    static func formatDuration(_ seconds: TimeInterval) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "0:00" }
        let total = Int(seconds.rounded())
        return "\(total / 60):\(String(format: "%02d", total % 60))"
    }
}

struct MusicPageResponse: Codable {
    let data: [MusicTrack]
    let total: Int
    let page: Int
    let pageSize: Int
    let totalPages: Int
}

struct MusicCategory: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let slug: String?
    let description: String?
    let icon: String?
}
