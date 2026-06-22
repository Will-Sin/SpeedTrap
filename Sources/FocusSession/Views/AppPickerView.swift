import SwiftUI

struct AppPickerView: View {
    @Binding var profile: SessionProfile
    @StateObject private var scanner = AppScanner()
    @State private var search = ""

    private var filtered: [AppInfo] {
        if search.isEmpty { return scanner.apps }
        return scanner.apps.filter {
            $0.name.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            headerBar

            if scanner.apps.isEmpty {
                loadingView
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 12)], spacing: 12) {
                        ForEach(filtered) { app in
                            AppTile(
                                app: app,
                                isSelected: profile.blockedAppBundleIDs.contains(app.bundleID),
                                mode: profile.blockMode
                            ) {
                                toggle(app)
                            }
                        }
                    }
                    .padding(16)
                }
            }
        }
        .task { scanner.scan() }
    }

    private var headerBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Search apps…", text: $search)
                .textFieldStyle(.plain)
            if !search.isEmpty {
                Button { search = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            Spacer()
            Text(selectionLabel)
                .foregroundStyle(.secondary)
                .font(.caption)
            Divider().frame(height: 16)
            Button(allVisibleSelected ? "Deselect All" : "Select All") {
                toggleAll()
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.accentColor)
            .font(.caption)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private var allVisibleSelected: Bool {
        !filtered.isEmpty && filtered.allSatisfy { profile.blockedAppBundleIDs.contains($0.bundleID) }
    }

    private func toggleAll() {
        if allVisibleSelected {
            filtered.forEach { profile.blockedAppBundleIDs.remove($0.bundleID) }
        } else {
            filtered.forEach { profile.blockedAppBundleIDs.insert($0.bundleID) }
        }
    }

    private var selectionLabel: String {
        let count = profile.blockedAppBundleIDs.count
        if count == 0 { return "No apps selected" }
        let verb = profile.blockMode == .blocklist ? "blocked" : "allowed"
        return "\(count) app\(count == 1 ? "" : "s") \(verb)"
    }

    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text("Scanning applications…")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func toggle(_ app: AppInfo) {
        if profile.blockedAppBundleIDs.contains(app.bundleID) {
            profile.blockedAppBundleIDs.remove(app.bundleID)
        } else {
            profile.blockedAppBundleIDs.insert(app.bundleID)
        }
    }
}

struct AppTile: View {
    let app: AppInfo
    let isSelected: Bool
    let mode: BlockMode
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Image(nsImage: app.icon)
                    .resizable()
                    .frame(width: 40, height: 40)
                Text(app.name)
                    .font(.caption)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                if isSelected {
                    Label(mode == .blocklist ? "Blocked" : "Allowed",
                          systemImage: mode == .blocklist ? "slash.circle.fill" : "checkmark.circle.fill")
                        .font(.caption2)
                        .foregroundStyle(mode == .blocklist ? .red : .green)
                }
            }
            .frame(width: 120, height: 90)
            .padding(10)
            .background(
                isSelected
                    ? (mode == .blocklist ? Color.red.opacity(0.08) : Color.green.opacity(0.08))
                    : Color.clear,
                in: RoundedRectangle(cornerRadius: 10)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected
                            ? (mode == .blocklist ? Color.red.opacity(0.4) : Color.green.opacity(0.4))
                            : Color.secondary.opacity(0.15),
                            lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
