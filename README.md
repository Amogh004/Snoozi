# Snoozi 🐑

**Count sheep to fall asleep — the classic ritual, as a calm, minimal iOS app.**

Tap anywhere on screen, a sheep jumps the fence and vanishes, your count goes up. That's the whole app. No numbers to type, nothing to aim at, no reason to keep your eyes open — just a repetitive, low-effort motion to help your mind switch off.

## Features

- **Tap anywhere to count** — no buttons to find in the dark
- **A sheep that actually jumps the fence** — arcs over, tumbles slightly, vanishes on the far side, then a new one fades in and waits
- **Haptic feedback** on every tap, with a distinct pulse every 10th sheep
- **A soft "boing" sound**, synthesized in code (no audio files, no format issues)
- **Home Screen widget** — shows tonight's count at a glance, automatically relabels to "last night" after midnight so it never shows stale numbers
- **Optional bedtime reminder** — set a time in Settings and get a gentle daily nudge
- **Dark, minimal night theme** throughout — the whole point is to be boring enough to actually work

## Built with

- SwiftUI (iOS 16+)
- WidgetKit, for the Home Screen widget
- App Groups, to share today's count between the app and the widget
- AVAudioEngine, for the synthesized tap sound
- UserNotifications, for the bedtime reminder

## Project structure

```
Snoozi/                    Main app target
├── SnooziApp.swift
├── RootView.swift          Intro → main screen crossfade
├── IntroView.swift
├── ContentView.swift        Main counting screen
├── SheepScene.swift         Idle/jump state machine
├── SheepView.swift          The sheep itself
├── WoodenFence.swift
├── StarsBackground.swift
├── SettingsView.swift        Bedtime reminder settings
├── SoundManager.swift
├── HapticManager.swift
├── NotificationManager.swift
├── SharedStore.swift         App Group persistence (shared with widget)
└── Assets.xcassets

SnooziWidget/               Widget extension target
└── SnooziWidget.swift
```

## Setup

1. Open `Snoozi.xcodeproj` in Xcode
2. Both the `Snoozi` and `SnooziWidgetExtension` targets need the **same App Group** enabled under Signing & Capabilities — update `SharedStore.appGroupID` to match your own group identifier
3. Build and run the `Snoozi` scheme
4. To add the widget: long-press your Home Screen → **+** → search "Snoozi"

## Inspiration

Built after seeing [Girgetto's Snoozi](https://github.com/Girgetto/snoozi) — a fun numpad-based take on the same idea. This version leans further into the "boring on purpose" philosophy: no numbers, no aiming, just tap and drift off.

## License

Personal project — no license specified yet.
