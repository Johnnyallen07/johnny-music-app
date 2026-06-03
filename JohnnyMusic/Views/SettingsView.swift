import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var library: MusicLibrary
    @State private var apiBase = AppSettings.apiBaseURL.absoluteString

    var body: some View {
        NavigationStack {
            Form {
                Section("API") {
                    TextField("https://api.johnnyallen.blog", text: $apiBase)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)

                    Button("保存并刷新") {
                        if let url = URL(string: apiBase.trimmingCharacters(in: .whitespacesAndNewlines)) {
                            AppSettings.apiBaseURL = url
                            Task { await library.reload() }
                            dismiss()
                        }
                    }
                }

                Section("本地 API") {
                    Text("手机连接电脑本地服务时，请填电脑局域网地址，例如 http://192.168.1.23:3001。")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("设置")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
}
