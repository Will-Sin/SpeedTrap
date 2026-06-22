import SwiftUI

struct SessionSidebarView: View {
    @EnvironmentObject var store: SessionStore
    @Binding var selectedID: UUID?

    var body: some View {
        List(selection: $selectedID) {
            ForEach(store.profiles) { profile in
                Label {
                    Text(profile.name)
                } icon: {
                    Text(profile.emoji)
                }
                .tag(profile.id)
            }
            .onDelete(perform: store.delete)
        }
        .navigationTitle("Sessions")
        .safeAreaInset(edge: .bottom) {
            Button(action: {
                store.add()
                selectedID = store.profiles.last?.id
            }) {
                Label("New Session", systemImage: "plus")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
        }
    }
}
