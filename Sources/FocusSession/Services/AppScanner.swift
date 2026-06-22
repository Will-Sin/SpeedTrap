import AppKit
import Foundation

@MainActor
class AppScanner: ObservableObject {
    @Published var apps: [AppInfo] = []

    func scan() {
        let dirs = [
            URL(fileURLWithPath: "/Applications"),
            URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Applications"),
        ]
        var found: [AppInfo] = []
        let ws = NSWorkspace.shared
        for dir in dirs {
            guard let contents = try? FileManager.default.contentsOfDirectory(
                at: dir, includingPropertiesForKeys: nil
            ) else { continue }
            for url in contents where url.pathExtension == "app" {
                guard
                    let bundle = Bundle(url: url),
                    let bundleID = bundle.bundleIdentifier
                else { continue }
                let name = bundle.infoDictionary?["CFBundleDisplayName"] as? String
                    ?? bundle.infoDictionary?["CFBundleName"] as? String
                    ?? url.deletingPathExtension().lastPathComponent
                let icon = ws.icon(forFile: url.path)
                found.append(AppInfo(name: name, bundleID: bundleID, icon: icon, url: url))
            }
        }
        apps = found.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
