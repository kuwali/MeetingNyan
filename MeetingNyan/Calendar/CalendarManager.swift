import EventKit
import Combine

class CalendarManager: ObservableObject {
    private let store = EKEventStore()
    private let settings: AppSettings
    private var pollTimer: Timer?
    private var alreadyAlerted: Set<String> = []

    @Published var upcomingMeetings: [Meeting] = []
    @Published var allCalendars: [EKCalendar] = []

    init(settings: AppSettings) {
        self.settings = settings
    }

    func requestAccessAndStart() {
        if #available(macOS 14.0, *) {
            store.requestFullAccessToEvents { [weak self] granted, error in
                DispatchQueue.main.async {
                    if granted {
                        self?.loadCalendars()
                        self?.startPolling()
                    } else {
                        print("MeetingNyan: Calendar access denied — \(error?.localizedDescription ?? "unknown")")
                    }
                }
            }
        } else {
            store.requestAccess(to: .event) { [weak self] granted, _ in
                DispatchQueue.main.async {
                    if granted {
                        self?.loadCalendars()
                        self?.startPolling()
                    }
                }
            }
        }
    }

    func loadCalendars() {
        allCalendars = store.calendars(for: .event)
        if settings.enabledCalendarIdentifiers.isEmpty {
            settings.enabledCalendarIdentifiers = allCalendars.map { $0.calendarIdentifier }
        }
    }

    private func startPolling() {
        pollTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            self?.checkForUpcomingMeetings()
        }
        checkForUpcomingMeetings()
    }

    func checkForUpcomingMeetings() {
        let now = Date()
        let end = now.addingTimeInterval(30 * 60)
        let predicate = store.predicateForEvents(withStart: now, end: end, calendars: enabledCalendars())
        let events = store.events(matching: predicate)

        let meetings = events.compactMap { event -> Meeting? in
            guard !event.isAllDay else { return nil }
            return Meeting(
                id: event.eventIdentifier,
                title: event.title ?? "Meeting",
                startDate: event.startDate,
                joinURL: extractJoinURL(from: event),
                calendarIdentifier: event.calendar.calendarIdentifier
            )
        }

        DispatchQueue.main.async {
            self.upcomingMeetings = meetings
            self.triggerAlertsIfNeeded(meetings: meetings)
        }
    }

    private func triggerAlertsIfNeeded(meetings: [Meeting]) {
        for meeting in meetings {
            let minutes = meeting.minutesUntilStart
            guard minutes <= settings.alertMinutesBefore, minutes >= 0 else { continue }
            guard !alreadyAlerted.contains(meeting.id) else { continue }
            alreadyAlerted.insert(meeting.id)
            OverlayWindowController.shared.show(meeting: meeting)
        }
        // Drop IDs for meetings that are no longer in the upcoming window
        let currentIDs = Set(meetings.map { $0.id })
        alreadyAlerted = alreadyAlerted.intersection(currentIDs)
    }

    private func enabledCalendars() -> [EKCalendar]? {
        guard !settings.enabledCalendarIdentifiers.isEmpty else { return nil }
        return allCalendars.filter { settings.enabledCalendarIdentifiers.contains($0.calendarIdentifier) }
    }

    private func extractJoinURL(from event: EKEvent) -> URL? {
        if let url = event.url { return url }

        let patterns = [
            "https://[\\w.-]+\\.zoom\\.us/[^\\s<>\"']+",
            "https://meet\\.google\\.com/[^\\s<>\"']+",
            "https://teams\\.microsoft\\.com/[^\\s<>\"']+",
            "https://[\\w.-]+\\.webex\\.com/[^\\s<>\"']+",
        ]
        let text = (event.notes ?? "") + " " + (event.location ?? "")

        for pattern in patterns {
            if let range = text.range(of: pattern, options: .regularExpression) {
                if let url = URL(string: String(text[range])) {
                    return url
                }
            }
        }
        return nil
    }

    func nextMeetingSummary() -> String {
        guard let next = upcomingMeetings.sorted(by: { $0.startDate < $1.startDate }).first else {
            return "No upcoming meetings"
        }
        return "Next: \(next.title) at \(next.formattedStartTime)"
    }
}
