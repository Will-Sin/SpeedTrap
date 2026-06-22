import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: SessionStore
    @State private var selectedID: UUID?

    var selectedProfile: Binding<SessionProfile>? {
        guard let id = selectedID,
              let idx = store.profiles.firstIndex(where: { $0.id == id })
        else { return nil }
        return $store.profiles[idx]
    }

    var body: some View {
        NavigationSplitView {
            SessionSidebarView(selectedID: $selectedID)
        } detail: {
            if let binding = selectedProfile {
                ProfileEditorView(profile: binding)
            } else {
                emptyState
            }
        }
        .overlay(alignment: .bottom) {
            if store.activeSession != nil {
                ActiveSessionBanner()
                    .padding()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "timer")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("Select a session to edit")
                .foregroundStyle(.secondary)
            Button("New Session") { store.add() }
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
