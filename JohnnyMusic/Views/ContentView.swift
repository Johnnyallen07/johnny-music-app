import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var library: MusicLibrary
    @EnvironmentObject private var player: AudioPlayer
    @EnvironmentObject private var downloads: DownloadManager
    @State private var showingSettings = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                List {
                    categoryPicker

                    if let error = library.errorMessage {
                        Text(error)
                            .foregroundStyle(.red)
                    }

                    ForEach(library.tracks) { track in
                        TrackRow(track: track)
                            .environmentObject(library)
                            .environmentObject(player)
                            .environmentObject(downloads)
                            .listRowSeparator(.hidden)
                            .task {
                                if track.id == library.tracks.last?.id {
                                    await library.loadMore()
                                }
                            }
                    }

                    if library.isLoading {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                        .listRowSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
                .safeAreaInset(edge: .bottom) {
                    if player.currentTrack != nil {
                        MiniPlayer()
                            .environmentObject(player)
                            .environmentObject(downloads)
                            .padding(.horizontal)
                            .padding(.bottom, 8)
                            .background(.ultraThinMaterial)
                    }
                }
            }
            .navigationTitle("Johnny Music")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .searchable(text: $library.searchText, prompt: "搜索歌曲、作曲家、演奏者")
            .onChange(of: library.searchText) { _, _ in
                library.scheduleReload()
            }
            .onAppear {
                if library.tracks.isEmpty {
                    library.loadInitial()
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
                    .environmentObject(library)
            }
        }
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                CategoryChip(title: "全部", isSelected: library.selectedCategory == "all") {
                    library.selectedCategory = "all"
                    Task { await library.reload() }
                }
                ForEach(library.categories) { category in
                    CategoryChip(title: category.name, isSelected: library.selectedCategory == category.name) {
                        library.selectedCategory = category.name
                        Task { await library.reload() }
                    }
                }
            }
            .padding(.vertical, 8)
        }
        .listRowSeparator(.hidden)
    }
}

private struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .foregroundStyle(isSelected ? .white : .primary)
                .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
