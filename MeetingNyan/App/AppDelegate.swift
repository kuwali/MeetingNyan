import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    let calendarManager = CalendarManager(settings: AppSettings.shared)
    var menuBarManager: MenuBarManager?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        menuBarManager = MenuBarManager(calendarManager: calendarManager, settings: AppSettings.shared)
        calendarManager.requestAccessAndStart()
    }
}
