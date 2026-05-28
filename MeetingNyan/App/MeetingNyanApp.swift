import SwiftUI

@main
struct MeetingNyanApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            PreferencesView()
                .environmentObject(appDelegate.calendarManager)
        }
    }
}
