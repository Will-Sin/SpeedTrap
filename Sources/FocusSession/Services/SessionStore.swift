import Foundation
import Combine

@MainActor
class SessionStore: ObservableObject {
    @Published var profiles: [SessionProfile] = []
    @Published var activeSession: ActiveSession? = nil

    private let saveURL: URL = {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = support.appendingPathComponent("FocusSession", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("profiles.json")
    }()

    init() {
        load()
        if profiles.isEmpty {
            profiles = SessionProfile.examples
            save()
        }
    }

    func add() {
        let p = SessionProfile(name: "New Session")
        profiles.append(p)
        save()
    }

    func delete(at offsets: IndexSet) {
        profiles.remove(atOffsets: offsets)
        save()
    }

    func save() {
        guard let data = try? JSONEncoder().encode(profiles) else { return }
        try? data.write(to: saveURL)
    }

    func load() {
        guard
            let data = try? Data(contentsOf: saveURL),
            let decoded = try? JSONDecoder().decode([SessionProfile].self, from: data)
        else { return }
        profiles = decoded
    }

    func startSession(profile: SessionProfile) {
        guard activeSession == nil else { return }
        let session = ActiveSession(profile: profile)
        activeSession = session
        BlockingService.shared.activate(profile: profile)
    }

    func endSession() {
        BlockingService.shared.deactivate()
        activeSession = nil
    }
}

class ActiveSession: ObservableObject {
    let profile: SessionProfile
    let startedAt: Date = Date()
    @Published var secondsRemaining: Int
    private var timer: Timer?

    init(profile: SessionProfile) {
        self.profile = profile
        self.secondsRemaining = profile.sessionDurationMinutes * 60
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            if self.secondsRemaining > 0 {
                self.secondsRemaining -= 1
            }
        }
    }

    deinit { timer?.invalidate() }

    var formattedTime: String {
        let m = secondsRemaining / 60
        let s = secondsRemaining % 60
        return String(format: "%d:%02d", m, s)
    }
}
