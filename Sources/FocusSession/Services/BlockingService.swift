import AppKit
import Foundation

class BlockingService {
    static let shared = BlockingService()

    private var activeProfile: SessionProfile?
    private var appObserver: Any?

    func activate(profile: SessionProfile) {
        activeProfile = profile
        blockWebsites(profile: profile)
        startAppWatcher(profile: profile)
    }

    func deactivate() {
        unblockWebsites()
        stopAppWatcher()
        activeProfile = nil
    }

    // MARK: - Website blocking via /etc/hosts

    private let hostsPath = "/etc/hosts"
    private let marker = "# FocusSession"

    private func blockWebsites(profile: SessionProfile) {
        let domains = profile.blockedSites.map(\.cleanDomain)
        guard !domains.isEmpty else { return }

        let entries = domains.flatMap { d in
            ["127.0.0.1 \(d) \(marker)", "127.0.0.1 www.\(d) \(marker)"]
        }.joined(separator: "\n")

        let script = """
        do shell script "echo '\\n\(entries)' >> /etc/hosts" with administrator privileges
        """
        var error: NSDictionary?
        NSAppleScript(source: script)?.executeAndReturnError(&error)
    }

    private func unblockWebsites() {
        let script = """
        do shell script "sed -i '' '/\(marker)/d' /etc/hosts" with administrator privileges
        """
        var error: NSDictionary?
        NSAppleScript(source: script)?.executeAndReturnError(&error)
    }

    // MARK: - App blocking via NSWorkspace observation

    private func startAppWatcher(profile: SessionProfile) {
        appObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didLaunchApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] note in
            guard let self, let profile = self.activeProfile else { return }
            guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            else { return }
            guard let bundleID = app.bundleIdentifier else { return }

            let shouldKill: Bool
            switch profile.blockMode {
            case .blocklist:
                shouldKill = profile.blockedAppBundleIDs.contains(bundleID)
            case .allowlist:
                let isSystem = bundleID.hasPrefix("com.apple.finder") || bundleID == Bundle.main.bundleIdentifier
                shouldKill = !profile.blockedAppBundleIDs.contains(bundleID) && !isSystem
            }

            if shouldKill {
                app.terminate()
            }
        }
    }

    private func stopAppWatcher() {
        if let obs = appObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(obs)
            appObserver = nil
        }
    }
}
