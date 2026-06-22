import SwiftUI

struct WebsiteListView: View {
    @Binding var profile: SessionProfile
    @State private var newDomain = ""
    @FocusState private var inputFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            addBar

            if profile.blockedSites.isEmpty {
                emptyState
            } else {
                List {
                    ForEach($profile.blockedSites) { $site in
                        SiteRow(site: $site, mode: profile.blockMode)
                    }
                    .onDelete { profile.blockedSites.remove(atOffsets: $0) }
                }
                .listStyle(.inset)
            }
        }
    }

    private var addBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "globe")
                .foregroundStyle(.secondary)
            TextField("Add domain, e.g. reddit.com", text: $newDomain)
                .textFieldStyle(.plain)
                .focused($inputFocused)
                .onSubmit { addDomain() }
            if !newDomain.isEmpty {
                Button("Add") { addDomain() }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
            }
            if !profile.blockedSites.isEmpty {
                Divider().frame(height: 16)
                Button("Clear All") { profile.blockedSites.removeAll() }
                    .buttonStyle(.plain)
                    .foregroundStyle(.red)
                    .font(.caption)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "globe.badge.chevron.backward")
                .font(.system(size: 40))
                .foregroundStyle(.tertiary)
            Text("No websites added")
                .foregroundStyle(.secondary)
            Text("Type a domain above to block or allow it during this session.")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 260)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func addDomain() {
        let clean = newDomain
            .lowercased()
            .replacingOccurrences(of: "https://", with: "")
            .replacingOccurrences(of: "http://", with: "")
            .replacingOccurrences(of: "www.", with: "")
            .trimmingCharacters(in: .init(charactersIn: "/"))
        guard !clean.isEmpty, !profile.blockedSites.contains(where: { $0.cleanDomain == clean }) else {
            newDomain = ""
            return
        }
        profile.blockedSites.append(BlockedSite(domain: clean))
        newDomain = ""
    }
}

struct SiteRow: View {
    @Binding var site: BlockedSite
    let mode: BlockMode

    var body: some View {
        HStack(spacing: 10) {
            faviconPlaceholder
            Text(site.cleanDomain)
                .font(.body)
            Spacer()
            statusBadge
        }
        .padding(.vertical, 2)
    }

    private var faviconPlaceholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.secondary.opacity(0.1))
                .frame(width: 28, height: 28)
            Image(systemName: "globe")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var statusBadge: some View {
        let isBlocked = mode == .blocklist
        return Label(
            isBlocked ? "Blocked" : "Allowed",
            systemImage: isBlocked ? "slash.circle.fill" : "checkmark.circle.fill"
        )
        .font(.caption)
        .foregroundStyle(isBlocked ? .red : .green)
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(
            (isBlocked ? Color.red : Color.green).opacity(0.08),
            in: Capsule()
        )
    }
}
