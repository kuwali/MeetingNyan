# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

MeetingNyan is a macOS menu bar app (Swift/SwiftUI) that polls Calendar.app via EventKit and shows a full-screen Nyan Cat animation overlay with a "Join Meeting" button N minutes before each event. The Xcode project does not yet exist — this repo contains only the specification.

## Build Commands

```bash
# Open project in Xcode
open MeetingNyan.xcodeproj

# CLI build (Debug)
xcodebuild -project MeetingNyan.xcodeproj -scheme MeetingNyan -configuration Debug build

# CLI build (Release)
xcodebuild -project MeetingNyan.xcodeproj -scheme MeetingNyan -configuration Release build
```

## Planned Project Structure

```
MeetingNyan/
├── MeetingNyan.xcodeproj/
└── MeetingNyan/
    ├── App/
    │   ├── MeetingNyanApp.swift          # @main, NSApplicationDelegateAdaptor
    │   └── AppDelegate.swift             # Wires up CalendarManager + MenuBarManager
    ├── MenuBar/
    │   └── MenuBarManager.swift          # NSStatusItem, dropdown, test trigger
    ├── Calendar/
    │   └── CalendarManager.swift         # EventKit polling, alert deduplication, URL extraction
    ├── Overlay/
    │   ├── OverlayWindowController.swift # Creates one NSWindow per screen at .screenSaver level
    │   ├── OverlayView.swift             # SwiftUI overlay: NyanCatView + MeetingHUDView
    │   ├── NyanCatView.swift             # Sprite animation + RainbowTrailView; emoji fallback
    │   └── SoundManager.swift            # AVAudioPlayer wrapper for looped nyan_cat.mp3
    ├── Preferences/
    │   └── PreferencesView.swift         # SwiftUI Form for all AppSettings
    ├── Models/
    │   ├── AppSettings.swift             # UserDefaults-backed ObservableObject (singleton)
    │   └── Meeting.swift                 # Value type wrapping EKEvent data
    └── Assets.xcassets/
        └── NyanCat/                      # nyan_0…nyan_11 PNG frames (100×60px pixel art)
```

## Architecture

The app has no main window (`LSUIElement = YES`). Data flows from `CalendarManager` → `OverlayWindowController` → SwiftUI views, all wired in `AppDelegate.applicationDidFinishLaunching`.

**Key singletons:** `AppSettings.shared`, `OverlayWindowController.shared`, `SoundManager.shared`.

**Polling:** `CalendarManager` fires a 30-second `Timer` to scan the next 30 minutes of events. Deduplication uses an in-memory `Set<String>` of alerted event IDs (resets on relaunch by design).

**Multi-display:** `OverlayWindowController.show()` iterates `NSScreen.screens` and creates one borderless window per screen. Window level is `.screenSaver` to float above fullscreen apps.

**Join URL extraction:** `CalendarManager.extractJoinURL` checks `event.url` first, then regex-scans `notes + location` for Zoom/Meet/Teams/Webex patterns.

**Nyan Cat rendering:** `NyanCatSpriteView` loads `nyan_0…nyan_11` from `Assets.xcassets`; falls back to `EmojiNyanCatView` (🍰 + 😺) if sprites are missing. Speed and scale come from `AppSettings`.

## Required Xcode Setup

- **Info.plist:** `NSCalendarsUsageDescription`, `LSUIElement = YES`
- **Signing & Capabilities → App Sandbox:** enable Calendars
- **Deployment target:** macOS 13+ (macOS 14+ uses `requestFullAccessToEvents`; older uses `requestAccess(to:)` — both branches exist in `CalendarManager`)
- **No tests target** in v1

## Future Work (v1 out of scope)

- Launch at login via `SMAppService`
- Snooze button (re-alert in N minutes)
- Per-event skip/override
- Custom animation themes
