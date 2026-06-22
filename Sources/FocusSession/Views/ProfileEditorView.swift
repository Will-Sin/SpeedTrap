import SwiftUI

struct ProfileEditorView: View {
    @Binding var profile: SessionProfile
    @EnvironmentObject var store: SessionStore
    @State private var tab: Tab = .apps
    @State private var showBreakGlass = false

    enum Tab { case apps, websites }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: 12) {
                EmojiPicker(emoji: $profile.emoji)
                TextField("Session name", text: $profile.name)
                    .textFieldStyle(.plain)
                    .font(.title2.bold())
                Spacer()
                modeToggle
                durationPicker
                startButton
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(.bar)

            Divider()

            // Tab bar
            HStack(spacing: 0) {
                tabButton("Apps", tab: .apps, icon: "square.grid.2x2")
                tabButton("Websites", tab: .websites, icon: "globe")
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)

            Divider().padding(.top, 10)

            // Content
            Group {
                if tab == .apps {
                    AppPickerView(profile: $profile)
                } else {
                    WebsiteListView(profile: $profile)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onChange(of: profile) { store.save() }
        .sheet(isPresented: $showBreakGlass) {
            BreakGlassView { store.endSession() }
        }
    }

    private var modeToggle: some View {
        Picker("Mode", selection: $profile.blockMode) {
            ForEach(BlockMode.allCases, id: \.self) { mode in
                Text(mode.rawValue).tag(mode)
            }
        }
        .pickerStyle(.segmented)
        .frame(width: 220)
        .help("Block listed: ban specific items. Allow listed only: ban everything except listed items.")
    }

    private var durationPicker: some View {
        HStack(spacing: 4) {
            Image(systemName: "timer")
                .foregroundStyle(.secondary)
            Stepper("\(profile.sessionDurationMinutes) min",
                    value: $profile.sessionDurationMinutes,
                    in: 5...240, step: 5)
        }
    }

    private var startButton: some View {
        Group {
            if store.activeSession?.profile.id == profile.id {
                Button("End Session", role: .destructive) {
                    if profile.breakGlassEnabled {
                        showBreakGlass = true
                    } else {
                        store.endSession()
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            } else {
                Button("Start Session") {
                    store.startSession(profile: profile)
                }
                .buttonStyle(.borderedProminent)
                .disabled(store.activeSession != nil)
            }
        }
    }

    private func tabButton(_ label: String, tab: Tab, icon: String) -> some View {
        Button {
            self.tab = tab
        } label: {
            Label(label, systemImage: icon)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(self.tab == tab ? Color.accentColor.opacity(0.12) : .clear, in: RoundedRectangle(cornerRadius: 6))
                .foregroundStyle(self.tab == tab ? Color.accentColor : .secondary)
        }
        .buttonStyle(.plain)
    }
}

struct EmojiPicker: View {
    @Binding var emoji: String
    @State private var editing = false

    var body: some View {
        Button {
            editing = true
        } label: {
            Text(emoji)
                .font(.title)
                .padding(6)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .popover(isPresented: $editing) {
            TextField("Emoji", text: $emoji)
                .textFieldStyle(.roundedBorder)
                .frame(width: 80)
                .padding(12)
                .onSubmit { editing = false }
        }
    }
}

struct ActiveSessionBanner: View {
    @EnvironmentObject var store: SessionStore

    var body: some View {
        if let session = store.activeSession {
            HStack {
                Image(systemName: "lock.fill")
                Text("\(session.profile.emoji) \(session.profile.name) — \(session.formattedTime) remaining")
                    .bold()
                Spacer()
                Text("Session active")
                    .foregroundStyle(.secondary)
                    .font(.caption)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.accentColor.opacity(0.4)))
        }
    }
}

struct BreakGlassView: View {
    var onConfirm: () -> Void
    @Environment(\.dismiss) var dismiss
    @State private var passage = ""

    private let required = "Every time you quit a focus session early, you are actively training your brain to give up on hard work."

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("End session early?")
                .font(.title2.bold())
            Text("Type the passage below to confirm:")
                .foregroundStyle(.secondary)
            Text(required)
                .italic()
                .padding()
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
            TextEditor(text: $passage)
                .font(.body)
                .frame(height: 80)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(matched ? .green : Color.secondary.opacity(0.3)))
            HStack {
                Button("Cancel") { dismiss() }
                Spacer()
                Button("End Session", role: .destructive) {
                    onConfirm()
                    dismiss()
                }
                .disabled(!matched)
                .buttonStyle(.borderedProminent)
                .tint(.red)
            }
        }
        .padding(24)
        .frame(width: 480)
    }

    private var matched: Bool {
        passage.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            == required.lowercased()
    }
}
