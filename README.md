<div align="center">

# Jap Counter — Open-Source Native iOS Mala, Mantra & 108 Japa Counter App

**Built with Swift, SwiftUI, CoreHaptics, ActivityKit (Dynamic Island), WidgetKit, AVFoundation & AppIntents — 100% offline, zero ads, zero tracking.**

[![iOS 18+](https://img.shields.io/badge/iOS-18%2B-A855F7?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/Hunter28-lucky/IOS-jap-counter-app)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-Native-9333EA?style=for-the-badge&logo=swift&logoColor=white)](https://github.com/Hunter28-lucky/IOS-jap-counter-app)
[![License: MIT](https://img.shields.io/badge/License-MIT-4ADE80?style=for-the-badge)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-Welcome-C084FC?style=for-the-badge)](CONTRIBUTING.md)
[![Offline First](https://img.shields.io/badge/Privacy-100%25%20Offline-7C3AED?style=for-the-badge)](docs/privacy.html)
[![Zero Dependencies](https://img.shields.io/badge/Dependencies-Zero-D8B4FE?style=for-the-badge)](#architecture--tech-stack)

Created by **Harsh Bardhan Kumar (Krish Yogi)**

[Features](#key-features) • [Quick Start](#quick-start-install-on-iphone) • [Architecture](#architecture--tech-stack) • [FAQ](#frequently-asked-questions-faq) • [Contributing](#contributing) • [Hire Me](#hire-me--work-with-me)

</div>

---

## What is Jap Counter?

**Jap Counter** is a free, open-source **native iOS 18+ mantra, jaap, and 108 mala counter app** crafted in Swift and SwiftUI for effortless daily chanting, meditation, and mindfulness. Designed with a serene dark-mode midnight-black and electric-violet lotus aesthetic (plus a clean Light Mode), it combines tactile **CoreHaptics Taptic Engine feedback**, **Dynamic Island Live Activities**, a **blooming lotus completion animation**, **Devanagari mantra scripts**, **Siri Shortcuts**, **peaceful synthesized singing bowl audio**, and **crash-safe local persistence** — with no login, no ads, and zero third-party dependencies.

Whether you chant *Om Namah Shivaya*, *Gayatri Mantra*, *Maha Mrityunjaya Mantra*, *Hare Krishna Maha Mantra*, *Om Namah Bhagavate*, or your own personal affirmation, **anyone can freely use, modify, and contribute to this app**.

---

## Key Features

### Effortless Chanting & Counting
- **Large Full-Circle Tap-to-Count Ring** — tap anywhere inside the glowing ring (ideal for eyes-closed chanting) with expanding touch ripples, glowing endpoint orb, and anti-bounce protection so rapid tapping never double-counts or overshoots.
- **Flexible Targets** — default **108** mala beads plus presets **11, 21, 51, 216, 1008**, or any **custom number** (`1–100,000`).
- **Integrated Round & Today Counter** — minimal `ROUND` indicator above the count and live daily total softly below `/ target`.
- **Undo & Safe Reset** — exact previous-count reversal (never negative) and confirmation dialog on Reset that protects saved history and streaks.
- **Optional Secondary `+1` Button** — toggleable in Advanced Settings.
- **Keep Screen Awake** — prevents auto-lock only while actively chanting on the Counter screen.

### Sacred Animations & Visual Design
- **Dark Mode & Light Mode Lotus** — seamless feathered midnight-violet lotus artwork in Dark Mode, plus a crisp native vector pearl-lavender lotus over calm ripples in Light Mode (`Auto | Light | Dark`).
- **Animated Blooming Lotus Completion Screen** — when you reach your goal, a multi-layered procedural lotus blooms from a closed violet bud across 3 translucent petal rings to reveal a glowing golden core, upward light rays, pollen sparkles, water ripples, and drifting petals (tap the lotus to replay).
- **Milestone Breathing Glow & Haptic** — expanding purple aura pulse and gentle double-pulse haptic at **25%, 50%, and 75%** (`27 / 54 / 81` for `108`).
- **Toggleable Ambient Ring Breathing Glow** — slow 3.6-second meditative halo glow around the ring (turn On/Off in Settings).

### Native iOS 18 & Apple Ecosystem Features
- **Dynamic Island & Lock Screen Live Activity** (`ActivityKit` + `WidgetKit`) — displays your custom layered **lotus logo**, live count (`45/108`), mantra name, remaining count, and progress bar. Automatically clears on force-quit (`applicationWillTerminate`), cleans up stale activities on relaunch, and expires after 15 minutes of inactivity.
- **Siri App Shortcuts** (`AppIntents`) — hands-free phrases:
  - *"Hey Siri, start chanting in Jap Counter"*
  - *"Hey Siri, how many chants today in Jap Counter"*
- **Built-in Wi-Fi Companion (Mac / Browser)** — optional native `NWListener` local server in **Settings → Advanced Settings → Wi-Fi Companion**. Open the displayed local URL in **Safari on your Mac** (same Wi-Fi, **no Mac app to install**) to chant with **`Space`**, press **`Z`** to Undo, switch mantras/targets, and view stats live.
- **Daily Reminder Notifications** (`UNUserNotificationCenter`) — local repeating reminders at your chosen time.

### Customisable Haptics & Peaceful Audio
- **CoreHaptics + UIKit Fallback** — master toggle, **Light / Medium / Strong** intensity, 5 patterns (*Light Tap*, *Soft Tap*, *Firm Tap*, *Double Tap*, and tunable *Custom* pulse count/sharpness/gap), completion haptics, frequency filters (*every count, every 5, every 10, completion only, disabled*), and live Test buttons.
- **6 Bundled Synthesized WAV Sounds** (`AVFoundation`) — *Soft Bead*, *Crystal Chime*, *Temple Ping*, *Water Drop*, *Completion Singing Bowl*, and loopable *136 Hz Om Drone Ambience*. Uses `.ambient` mixing so it respects Silent Mode and won't interrupt background audio.

### Multi-Mantra Tracking, Real History & Streaks
- **5 Built-In Mantras with Devanagari Scripts** + unlimited custom mantras (long-press to edit/delete, optional script line). Each mantra tracks its own active progress and lifetime history independently.
- **Real Analytics Only (Zero Fake Data)** — Today's Total & Rounds, **7 Days / 30 Days / 3 Months** bar charts, **Current & Longest Streaks**, Daily Progress checkmarks, **More Stats** (*Overview / Weekly / Monthly*, smooth area/line trend chart, per-mantra breakdown), and filterable Activity History.
- **Crash-Safe Atomic Persistence** — off-main-thread atomic JSON writes with automatic `.bak` backup recovery, synchronous flush on background/termination, and one-tap **JSON Backup Export**.

---

## Quick Start (Install on iPhone)

### 1. Clone the repository
```bash
git clone https://github.com/Hunter28-lucky/IOS-jap-counter-app.git
cd IOS-jap-counter-app
```

### 2. Open & Run in Xcode 16+
1. Open `JapCounter.xcodeproj` in **Xcode 16 or newer**.
2. Select **JapCounter** and **JapCounterWidget** targets → **Signing & Capabilities**:
   - Check **Automatically manage signing**
   - Select your Apple Account under **Team** (free Personal Team works!)
   - Change the Bundle Identifiers to something unique (e.g. `com.yourname.japcounter` and `com.yourname.japcounter.widget`).
3. Connect your **iPhone** via USB, unlock & tap **Trust**, enable **Developer Mode** if prompted (**Settings → Privacy & Security → Developer Mode**), choose your iPhone, and press **Run (`⌘R`)**.
4. First launch on a free Apple Account: trust your profile under **Settings → General → VPN & Device Management**.

### 3. Run Automated Unit Tests
```bash
swiftc -swift-version 5 \
  JapCounter/Models/Mantra.swift \
  JapCounter/Models/PrayerSession.swift \
  JapCounter/Models/UserSettings.swift \
  JapCounter/Services/CounterEngine.swift \
  JapCounter/Services/PersistenceManager.swift \
  JapCounterTests/CounterEngineTests.swift \
  -o /tmp/japcounter_tests && /tmp/japcounter_tests && rm /tmp/japcounter_tests
```

---

## Architecture & Tech Stack

| Layer | Technology |
|---|---|
| **UI Framework** | SwiftUI (iOS 18.0+, Portrait, Dynamic Type & VoiceOver) |
| **Language** | Swift (zero third-party packages) |
| **Live Activities** | `ActivityKit` + `WidgetKit` (`JapCounterWidget` extension) |
| **Haptics** | `CoreHaptics` + `UIImpactFeedbackGenerator` fallback |
| **Audio** | `AVFoundation` round-robin `AVAudioPlayer` pool |
| **Voice / Shortcuts** | `AppIntents` (Siri Shortcuts) |
| **Local Wi-Fi Companion** | `Network.framework` (`NWListener`) |
| **Notifications** | `UserNotifications` (local repeating triggers) |
| **Persistence** | Atomic JSON + `.bak` recovery (Application Support) |
| **App Size** | `~11 MB` Debug build (`~4–5 MB` estimated Release build) |

```text
IOS-jap-counter-app/
├── JapCounter.xcodeproj/
├── JapCounter/
│   ├── App/JapCounterApp.swift
│   ├── Models/ (Mantra, PrayerSession, UserSettings)
│   ├── Theme/JapTheme.swift
│   ├── Services/ (CounterEngine, CounterManager, PersistenceManager,
│   │              HapticManager, SoundManager, NotificationManager,
│   │              LiveActivityManager, JapCounterIntents, LocalCompanionServer)
│   ├── Components/ (CircularProgressView, BloomingLotusView, LightModeLotusHero,
│   │                LotusGlyph, CounterButton, StatCard, CustomTabBar)
│   ├── Views/ (ContentView, CounterView, CompletionView, HistoryView,
│   │           MoreStatsView, SettingsView, TargetSelectionView,
│   │           MantraSelectionView, HapticSettingsView, SoundSettingsView,
│   │           ActivityHistoryView)
│   └── Resources/ (Assets.xcassets + 6 synthesized WAV audio files)
├── JapCounterWidget/ (Dynamic Island & Lock Screen Live Activity)
├── Shared/ (JapCounterActivityAttributes, SharedLotusShape)
├── JapCounterTests/ (167+ unit assertions covering counting, streaks & recovery)
├── docs/ (GitHub Pages SEO landing page, privacy policy, sitemap & robots.txt)
├── APP_STORE_ASO.md (Complete App Store Optimization / SEO launch kit)
├── CONTRIBUTING.md
└── LICENSE (MIT)
```

---

## Frequently Asked Questions (FAQ)

### Is Jap Counter free and open source?
Yes. Jap Counter is released under the [MIT License](LICENSE). You can use it for free, learn from the SwiftUI source code, fork it, and submit pull requests.

### Does Jap Counter work offline without login or ads?
Yes. 100% of counting, haptics, audio, history, streaks, reminders, and local backups work completely offline with **zero ads, zero accounts, and zero tracking** (`Data Not Collected`).

### How do I install Jap Counter on my iPhone without paying \$99 for the App Store?
You can install it directly using Xcode and a free Apple Personal Team account (see [Quick Start](#quick-start-install-on-iphone)). Free Personal Team builds remain active for 7 days and can be refreshed anytime via Xcode without losing your saved chant history.

### Does it support iPhone Dynamic Island and Siri?
Yes. The app includes a native `JapCounterWidget` extension displaying your **custom lotus emblem** and live count in the Dynamic Island and Lock Screen, plus native Siri App Shortcuts (*"Start chanting in Jap Counter"*).

### How can I control my counter from a Mac on the same Wi-Fi?
No Mac app installation is required. Enable **Settings → Advanced Settings → Wi-Fi Companion (Mac Browser)** on your iPhone, then open the shown local URL in Safari on your Mac to chant with the `Space` bar.

---

## Contributing

**Contributions are open and warmly welcomed!** Whether it's new mantra collections, localization (Hindi / Sanskrit / regional languages), Home Screen widgets, accessibility improvements, sound themes, or UI polish:

1. Fork this repository
2. Create a feature branch (`git checkout -b feat/your-improvement`)
3. Commit your changes and open a Pull Request

Read [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines and `good first issue` ideas. If this project helped you, please consider giving it a **Star** — it helps more developers and meditators discover it!

---

## App Store SEO / ASO Kit

Want to launch this on the App Store yourself or learn mobile ASO? Check out [APP_STORE_ASO.md](APP_STORE_ASO.md) for exact App Store Connect metadata, keyword fields, screenshot plan, and growth checklist.

---

## Hire Me / Why Hire Harsh Bardhan Kumar (Krish Yogi) for iOS?

This app was designed, architected, and built by **Harsh Bardhan Kumar (Krish Yogi)** — open for **freelance, contract, and full-time native iOS / SwiftUI development** worldwide.

- **Native Apple Stack:** Swift, SwiftUI, iOS 18+, Dynamic Island / ActivityKit, WidgetKit, CoreHaptics, AVFoundation, Siri AppIntents & Network.framework.
- **Proof of Work:** Zero unnecessary dependencies, `~4 MB` estimated Release build, atomic crash-safe persistence, 167+ unit assertions, and pixel-faithful dark/light UI — all inspectable right in this repo.
- **Email:** [krrishyogi18@gmail.com](mailto:krrishyogi18@gmail.com?subject=Hire%20Harsh%20Bardhan%20Kumar%20%E2%80%94%20iOS%20Development)
- **GitHub:** [github.com/Hunter28-lucky](https://github.com/Hunter28-lucky)
- **Live Site:** [hunter28-lucky.github.io/IOS-jap-counter-app](https://hunter28-lucky.github.io/IOS-jap-counter-app/)
- **Project Issues / Contact:** [Open an Issue](https://github.com/Hunter28-lucky/IOS-jap-counter-app/issues)

---

## License

MIT License © 2026 **Harsh Bardhan Kumar (Krish Yogi)**. Free for personal use, learning, modification, and contribution.
