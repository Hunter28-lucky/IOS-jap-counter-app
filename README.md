# Jap Counter — Native iOS Application

**Created by Harsh Bardhan Kumar (Krish Yogi)**

A calm, premium, offline-first native iOS mantra & meditation counter built for **iPhone 16** (iOS 18+) using pure native Apple frameworks (`SwiftUI`, `CoreHaptics`, `AVFoundation`, `ActivityKit`, `WidgetKit`, `AppIntents`, and `UserNotifications`) — zero WebViews, zero ads, zero logins, zero third-party dependencies.

- **App Size:** `~11 MB` Debug build (`~4–5 MB` estimated Release build)
- **Privacy:** 100% offline — Data Not Collected ([privacy.html](privacy.html))
- **License:** [MIT License](LICENSE) © 2026 Harsh Bardhan Kumar (Krish Yogi)

---

## Highlights & Features

- **Main Counter Screen**
  - Midnight-black & electric-violet lotus aesthetic with seamless feathered dark-mode lotus artwork and native vector pearl-lavender Light Mode lotus.
  - Large full-circle tappable progress ring with expanding touch ripples, glowing endpoint orb, integrated `ROUND` & `today` counters, and toggleable **Ambient Ring Breathing Glow**.
  - **Milestone Breathing Glow & Haptic** pulse at 25%, 50%, and 75% (`27`, `54`, `81` for `108`).
  - Anti-bounce rapid-tap protection and completion overshoot guard.
  - **Undo** (exact reversal, never negative) and **Reset** (confirmation dialog protecting saved history).
  - Optional secondary `+1` button toggleable from Settings.

- **Blooming Lotus Completion Screen**
  - Multi-layered procedural **blooming lotus animation** unfolding from a closed violet bud across 3 translucent petal rings to reveal a glowing golden stamen core, light rays, pollen sparkles, concentric water ripples, and drifting petals (tap lotus to replay).

- **Dynamic Island & Lock Screen Live Activity**
  - Native `ActivityKit` + `WidgetKit` extension (`JapCounterWidget`) featuring our **custom layered lotus emblem**, live count (`45/108`), mantra name, remaining count, and progress bar.
  - Automatically clears on app termination (`applicationWillTerminate`), cleans up stale activities on relaunch, and sets a 15-minute `staleDate`.

- **Siri Shortcuts (`AppIntents`)**
  - *"Hey Siri, start chanting in Jap Counter"*
  - *"Hey Siri, how many chants today in Jap Counter"*

- **Mantras & Scripts**
  - 5 built-in mantras with serene Devanagari script (`ॐ नमः शिवाय`, Gayatri, Maha Mrityunjaya, Hare Krishna, Om Namah Bhagavate) + custom mantras with add/edit/delete and optional script lines.
  - Per-mantra saved progress and history — switching mantras never erases progress.

- **Customisable Haptics (`CoreHaptics` + UIKit fallback)**
  - Master toggle, Light/Medium/Strong intensity, 5 count patterns (including tunable Custom pulse count/sharpness/gap), separate completion haptics, frequency options, and Test buttons.

- **Peaceful Audio (`AVFoundation`)**
  - 6 synthesized WAV sound assets (*Soft Bead*, *Crystal Chime*, *Temple Ping*, *Water Drop*, *Completion Singing Bowl*, and loopable *136 Hz Om Drone*).
  - Round-robin `AVAudioPlayer` pool mixes cleanly with background audio (`.ambient`) and respects Silent Mode.

- **History, Streaks & More Stats**
  - Real data only: Today's Total & Rounds, 7 Days / 30 Days / 3 Months purple bar charts, Current & Longest Streaks, Daily Progress checkmarks, full filterable Activity History, Overview / Weekly / Monthly stats, smooth area/line trend chart, and per-mantra breakdown.

- **App Store ASO Kit**
  - Ready-to-use metadata, 100-char keywords, description, screenshot captions, and growth checklist in [APP_STORE_ASO.md](APP_STORE_ASO.md).

---

## Building & Running on Your iPhone

1. Open `JapCounter.xcodeproj` in **Xcode 16+**.
2. Select **JapCounter** and **JapCounterWidget** targets → **Signing & Capabilities** → check **Automatically manage signing**, pick your Apple Account under **Team**, and update the bundle IDs (`com.yourname.japcounter` & `com.yourname.japcounter.widget`).
3. Connect your iPhone via USB, enable **Developer Mode** if prompted (**Settings → Privacy & Security → Developer Mode**), select your iPhone, and press **Run (`⌘R`)**.

---

## Running Logic Unit Tests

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

## Author

**Harsh Bardhan Kumar (Krish Yogi)**
- Email: `krrishyogi18@gmail.com`
- GitHub: [Hunter28-lucky](https://github.com/Hunter28-lucky)
