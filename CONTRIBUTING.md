# Contributing to Jap Counter

Thank you for your interest in contributing to **Jap Counter** by **Harsh Bardhan Kumar (Krish Yogi)**! Contributions from developers, designers, and mindfulness enthusiasts are welcome and appreciated.

## How to Contribute

1. **Fork** the repository on GitHub.
2. **Clone** your fork locally:
   ```bash
   git clone https://github.com/<your-username>/IOS-jap-counter-app.git
   ```
3. **Create a branch** for your change:
   ```bash
   git checkout -b feat/short-description
   ```
4. **Build & Test** your changes:
   - Open `JapCounter.xcodeproj` in Xcode 16+ and confirm both `JapCounter` and `JapCounterWidget` build cleanly.
   - Run the unit tests:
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
5. **Commit** with a clear message and open a **Pull Request** describing what you improved and attaching screenshots if you changed UI.

## Great First Contribution Ideas (`good first issue`)
- Localization strings (Hindi, Sanskrit, Marathi, Tamil, Gujarati, Bengali, etc.)
- Home Screen & Lock Screen static `WidgetKit` widgets (daily total & streak)
- Guided 108-bead ring option
- Additional peaceful synthesized count sounds
- Sankalpa (daily round goal) progress indicator
- VoiceOver & Dynamic Type refinements

## Ground Rules
- Keep the app **100% offline-first**, ad-free, and zero third-party dependencies.
- Preserve backwards compatibility in `UserSettings` / `AppSnapshot` decoding so existing users never lose their saved counts or streaks.
- Match the midnight-black & electric-violet design system in `JapTheme.swift`.
