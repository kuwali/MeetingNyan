import AppKit
import Combine

class MenuBarManager {
    private var statusItem: NSStatusItem
    private let calendarManager: CalendarManager
    private let settings: AppSettings
    private var cancellables = Set<AnyCancellable>()

    init(calendarManager: CalendarManager, settings: AppSettings) {
        self.calendarManager = calendarManager
        self.settings = settings
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        setupStatusItem()
        subscribeToCalendarUpdates()
    }

    private func setupStatusItem() {
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "calendar.badge.clock", accessibilityDescription: "MeetingNyan")
        }
        buildMenu()
    }

    private func subscribeToCalendarUpdates() {
        calendarManager.$upcomingMeetings
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.buildMenu() }
            .store(in: &cancellables)
    }

    func buildMenu() {
        let menu = NSMenu()

        let nextItem = NSMenuItem(title: calendarManager.nextMeetingSummary(), action: nil, keyEquivalent: "")
        nextItem.isEnabled = false
        menu.addItem(nextItem)
        menu.addItem(.separator())

        let testItem = NSMenuItem(title: "Test Alert", action: #selector(testOverlay), keyEquivalent: "t")
        testItem.target = self
        menu.addItem(testItem)
        menu.addItem(.separator())

        let prefsItem = NSMenuItem(title: "Preferences…", action: #selector(openPreferences), keyEquivalent: ",")
        prefsItem.target = self
        menu.addItem(prefsItem)
        menu.addItem(.separator())

        menu.addItem(NSMenuItem(title: "Quit MeetingNyan", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))

        statusItem.menu = menu
    }

    @objc private func testOverlay() {
        OverlayWindowController.shared.show(meeting: Meeting(
            title: "Test Meeting",
            startDate: Date().addingTimeInterval(60),
            joinURL: URL(string: "https://zoom.us"),
            calendarIdentifier: ""
        ))
    }

    @objc private func openPreferences() {
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
