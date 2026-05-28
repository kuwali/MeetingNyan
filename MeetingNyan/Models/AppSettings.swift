import Foundation
import Combine

class AppSettings: ObservableObject {
    static let shared = AppSettings()

    @Published var alertMinutesBefore: Int {
        didSet { UserDefaults.standard.set(alertMinutesBefore, forKey: "alertMinutesBefore") }
    }

    @Published var overlayDurationSeconds: Int {
        didSet { UserDefaults.standard.set(overlayDurationSeconds, forKey: "overlayDurationSeconds") }
    }

    @Published var nyanCatSpeed: Double {
        didSet { UserDefaults.standard.set(nyanCatSpeed, forKey: "nyanCatSpeed") }
    }

    @Published var nyanCatScale: Double {
        didSet { UserDefaults.standard.set(nyanCatScale, forKey: "nyanCatScale") }
    }

    @Published var showOnAllDisplays: Bool {
        didSet { UserDefaults.standard.set(showOnAllDisplays, forKey: "showOnAllDisplays") }
    }

    @Published var playSound: Bool {
        didSet { UserDefaults.standard.set(playSound, forKey: "playSound") }
    }

    @Published var enabledCalendarIdentifiers: [String] {
        didSet { UserDefaults.standard.set(enabledCalendarIdentifiers, forKey: "enabledCalendarIdentifiers") }
    }

    private init() {
        let d = UserDefaults.standard
        alertMinutesBefore = d.object(forKey: "alertMinutesBefore") as? Int ?? 2
        overlayDurationSeconds = d.object(forKey: "overlayDurationSeconds") as? Int ?? 30
        nyanCatSpeed = d.object(forKey: "nyanCatSpeed") as? Double ?? 300.0
        nyanCatScale = d.object(forKey: "nyanCatScale") as? Double ?? 1.5
        showOnAllDisplays = d.object(forKey: "showOnAllDisplays") as? Bool ?? true
        playSound = d.object(forKey: "playSound") as? Bool ?? true
        enabledCalendarIdentifiers = d.object(forKey: "enabledCalendarIdentifiers") as? [String] ?? []
    }
}
