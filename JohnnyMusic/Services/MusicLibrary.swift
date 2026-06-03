import Foundation

@MainActor
final class MusicLibrary: ObservableObject {
    @Published private(set) var tracks: [MusicTrack] = []
    @Published private(set) var categories: [MusicCategory] = []
    @Published private(set) var isLoading = false
    @Published var searchText = ""
    @Published var selectedCategory = "all"
    @Published var errorMessage: String?

    private var page = 1
    private var totalPages = 1
    private let pageSize = 40
    private var searchTask: Task<Void, Never>?

    var canLoadMore: Bool {
        page < totalPages && !isLoading
    }

    func loadInitial() {
        Task {
            await loadCategories()
            await reload()
        }
    }

    func scheduleReload() {
        searchTask?.cancel()
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 350_000_000)
            if Task.isCancelled { return }
            await reload()
        }
    }

    func reload() async {
        page = 1
        totalPages = 1
        tracks = []
        await loadMore()
    }

    func loadMore() async {
        guard !isLoading, page <= totalPages else { return }
        isLoading = true
        errorMessage = nil
        do {
            let response = try await MusicAPI().fetchTracks(
                page: page,
                pageSize: pageSize,
                search: searchText,
                category: selectedCategory
            )
            tracks.append(contentsOf: response.data)
            totalPages = max(response.totalPages, 1)
            page += 1
        } catch {
            errorMessage = "无法加载音乐：\(error.localizedDescription)"
        }
        isLoading = false
    }

    private func loadCategories() async {
        do {
            categories = try await MusicAPI().fetchCategories()
        } catch {
            categories = []
        }
    }
}
