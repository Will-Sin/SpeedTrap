# SpeedTrap

A Mac app for timed focus sessions with enforced app and website blocking.

Define named session profiles — each one specifies which apps and websites to block, how long to focus, and whether to run in blocklist mode (ban specific things) or allowlist mode (ban everything except specific things). Start a session, and SpeedTrap enforces it. Ending early requires typing a passage to confirm you actually mean it.

![macOS 14+](https://img.shields.io/badge/macOS-14%2B-blue) ![Swift](https://img.shields.io/badge/Swift-5.9-orange) ![License](https://img.shields.io/badge/license-MIT-green)

---

## Features

- **Named session profiles** — create as many as you need (Deep Work, Email, Design, etc.)
- **App blocking** — browse all installed apps and toggle which ones are blocked during a session
- **Website blocking** — add domains manually; SpeedTrap writes them to `/etc/hosts` when a session starts and cleans up when it ends
- **Two blocking modes per profile**
  - *Block listed* — everything is allowed except what you've flagged
  - *Allow listed only* — everything is blocked except what you've flagged
- **Select All / Deselect All** — quickly toggle entire app lists
- **Timed sessions** — set duration in 5-minute increments; a countdown runs in the session banner
- **Break-glass** — ending a session early requires typing a 20-word sentence, enough friction to stop impulse quits
- **Persistent profiles** — sessions are saved to `~/Library/Application Support/FocusSession/profiles.json`

---

## Requirements

- macOS 14 (Sonoma) or later
- Xcode 15 / Swift 5.9, or Swift installed via Xcode command line tools

---

## Running locally

```bash
git clone https://github.com/Will-Sin/SpeedTrap.git
cd SpeedTrap
bash run.sh
```

`run.sh` builds the project, wraps the binary in a minimal `.app` bundle (required for proper macOS rendering), and opens it.

The first time you start a session with website blocking, macOS will prompt for your administrator password to write to `/etc/hosts`. This is a one-time prompt per session start.

---

## How it works

| Feature | Mechanism |
|---|---|
| App blocking | `NSWorkspace` launch observer — blocked apps are terminated immediately on open |
| Website blocking | Writes `127.0.0.1 domain.com` entries to `/etc/hosts` via AppleScript with admin privileges; reverted on session end |
| Session persistence | `Codable` profiles stored as JSON in Application Support |
| Break-glass | Passage-matching sheet — session ends only when the exact text is typed |

No kernel extensions, no privileged helpers, no App Store entanglements. Straightforward macOS APIs throughout.

---

## Project structure

```
Sources/FocusSession/
├── FocusSessionApp.swift        # App entry point
├── Models/
│   ├── SessionProfile.swift     # Profile data model
│   ├── BlockedSite.swift        # Website entry model
│   └── AppInfo.swift            # Installed app model
├── Views/
│   ├── ContentView.swift        # Root window layout
│   ├── SessionSidebarView.swift # Profile list sidebar
│   ├── ProfileEditorView.swift  # Editor + session controls
│   ├── AppPickerView.swift      # App grid with search and select-all
│   └── WebsiteListView.swift    # Domain list with add/clear
└── Services/
    ├── AppScanner.swift         # Scans /Applications for installed apps
    ├── SessionStore.swift       # Profile persistence + active session state
    └── BlockingService.swift    # /etc/hosts writes + NSWorkspace observer
```

---

## Roadmap

- [ ] Menu bar icon with live countdown
- [ ] Session history and completion stats
- [ ] Scheduled sessions (start automatically at a set time)
- [ ] iCloud sync for profiles across Macs
- [ ] Harder enforcement via `pf` firewall rules for website blocking

---

## License

MIT
