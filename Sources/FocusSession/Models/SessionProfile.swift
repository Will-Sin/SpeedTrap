import Foundation

enum BlockMode: String, Codable, CaseIterable {
    case blocklist = "Block listed"
    case allowlist = "Allow listed only"
}

struct SessionProfile: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var emoji: String = "🎯"
    var blockMode: BlockMode = .blocklist
    var blockedAppBundleIDs: Set<String> = []
    var blockedSites: [BlockedSite] = []
    var sessionDurationMinutes: Int = 25
    var breakGlassEnabled: Bool = true

    static let empty = SessionProfile(name: "New Session")

    static let examples: [SessionProfile] = [
        {
            var p = SessionProfile(name: "Deep Work", emoji: "🧠")
            p.blockedAppBundleIDs = ["com.apple.mail", "com.twitterdev.twitter", "com.slack"]
            p.blockedSites = [
                BlockedSite(domain: "twitter.com"),
                BlockedSite(domain: "reddit.com"),
                BlockedSite(domain: "youtube.com"),
            ]
            p.sessionDurationMinutes = 50
            return p
        }(),
        {
            var p = SessionProfile(name: "Email", emoji: "📬", blockMode: .allowlist)
            p.blockedSites = [BlockedSite(domain: "mail.google.com", isAllowed: true)]
            p.sessionDurationMinutes = 15
            return p
        }(),
    ]
}
