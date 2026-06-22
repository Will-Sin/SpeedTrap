import Foundation

struct BlockedSite: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var domain: String
    // true = this is an allowlist entry (only relevant when profile is in allowlist mode)
    var isAllowed: Bool = false

    var cleanDomain: String {
        domain
            .lowercased()
            .replacingOccurrences(of: "https://", with: "")
            .replacingOccurrences(of: "http://", with: "")
            .replacingOccurrences(of: "www.", with: "")
            .trimmingCharacters(in: .init(charactersIn: "/"))
    }
}
