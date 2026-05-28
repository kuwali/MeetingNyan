import Foundation

struct Meeting: Identifiable, Equatable {
    let id: String
    let title: String
    let startDate: Date
    let joinURL: URL?
    let calendarIdentifier: String

    init(
        id: String = UUID().uuidString,
        title: String,
        startDate: Date,
        joinURL: URL?,
        calendarIdentifier: String = ""
    ) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.joinURL = joinURL
        self.calendarIdentifier = calendarIdentifier
    }

    var minutesUntilStart: Int {
        Int(startDate.timeIntervalSinceNow / 60)
    }

    var formattedStartTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: startDate)
    }
}
