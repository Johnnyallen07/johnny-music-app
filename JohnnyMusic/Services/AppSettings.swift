import Foundation

enum AppSettings {
    private static let apiBaseKey = "apiBaseURL"

    static var apiBaseURL: URL {
        get {
            if let raw = UserDefaults.standard.string(forKey: apiBaseKey),
               let url = URL(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)) {
                return url
            }
            return URL(string: "https://api.johnnyallen.blog")!
        }
        set {
            UserDefaults.standard.set(newValue.absoluteString, forKey: apiBaseKey)
        }
    }
}
