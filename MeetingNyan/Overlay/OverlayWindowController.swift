import AppKit
import SwiftUI

class OverlayWindowController {
    static let shared = OverlayWindowController()
    private var windows: [NSWindow] = []
    private var dismissTimer: Timer?
    private let settings = AppSettings.shared

    private init() {}

    func show(meeting: Meeting) {
        dismissTimer?.invalidate()
        dismissAll()

        let screens = settings.showOnAllDisplays
            ? NSScreen.screens
            : [NSScreen.main].compactMap { $0 }

        for screen in screens {
            let window = makeOverlayWindow(for: screen, meeting: meeting)
            window.makeKeyAndOrderFront(nil)
            windows.append(window)
        }

        SoundManager.shared.playNyanCat()

        dismissTimer = Timer.scheduledTimer(
            withTimeInterval: TimeInterval(settings.overlayDurationSeconds),
            repeats: false
        ) { [weak self] _ in
            self?.dismissAll()
        }
    }

    func dismissAll() {
        windows.forEach { $0.orderOut(nil) }
        windows.removeAll()
        dismissTimer?.invalidate()
        SoundManager.shared.stop()
    }

    private func makeOverlayWindow(for screen: NSScreen, meeting: Meeting) -> NSWindow {
        let window = NSWindow(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false,
            screen: screen
        )
        window.level = .screenSaver
        window.isOpaque = false
        window.backgroundColor = NSColor(red: 0.02, green: 0.02, blue: 0.10, alpha: 0.92)
        window.ignoresMouseEvents = false
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        let view = OverlayView(meeting: meeting) {
            OverlayWindowController.shared.dismissAll()
        }
        window.contentView = NSHostingView(rootView: view)
        return window
    }
}
