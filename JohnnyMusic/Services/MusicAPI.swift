import Foundation

struct MusicAPI {
    var baseURL: URL = AppSettings.apiBaseURL

    func fetchTracks(page: Int, pageSize: Int, search: String, category: String?) async throws -> MusicPageResponse {
        var components = URLComponents(url: baseURL.appending(path: "music"), resolvingAgainstBaseURL: false)!
        var items = [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "pageSize", value: String(pageSize))
        ]
        if !search.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            items.append(URLQueryItem(name: "search", value: search))
        }
        if let category, category != "all" {
            items.append(URLQueryItem(name: "category", value: category))
        }
        components.queryItems = items
        let (data, response) = try await URLSession.shared.data(from: components.url!)
        try validate(response)
        return try JSONDecoder().decode(MusicPageResponse.self, from: data)
    }

    func fetchCategories() async throws -> [MusicCategory] {
        let url = baseURL.appending(path: "music-categories")
        let (data, response) = try await URLSession.shared.data(from: url)
        try validate(response)
        return try JSONDecoder().decode([MusicCategory].self, from: data)
    }

    func incrementPlayCount(trackID: String) async {
        var request = URLRequest(url: baseURL.appending(path: "music/\(trackID)/play"))
        request.httpMethod = "PATCH"
        _ = try? await URLSession.shared.data(for: request)
    }

    private func validate(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
    }
}
