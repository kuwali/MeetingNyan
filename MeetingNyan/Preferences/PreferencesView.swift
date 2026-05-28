import SwiftUI

struct PreferencesView: View {
    @ObservedObject private var settings = AppSettings.shared
    @EnvironmentObject private var calendarManager: CalendarManager

    var body: some View {
        Form {
            Section("Alert Timing") {
                Stepper(
                    "Alert \(settings.alertMinutesBefore) min before meeting",
                    value: $settings.alertMinutesBefore,
                    in: 1...30
                )
                Stepper(
                    "Overlay stays for \(settings.overlayDurationSeconds) seconds",
                    value: $settings.overlayDurationSeconds,
                    in: 5...120
                )
            }

            Section("Nyan Cat") {
                HStack {
                    Text("Speed")
                    Slider(value: $settings.nyanCatSpeed, in: 100...800, step: 50)
                    Text("\(Int(settings.nyanCatSpeed)) pt/s")
                        .frame(width: 70)
                }
                HStack {
                    Text("Size")
                    Slider(value: $settings.nyanCatScale, in: 0.5...4.0, step: 0.5)
                    Text("×\(String(format: "%.1f", settings.nyanCatScale))")
                        .frame(width: 40)
                }
                Toggle("Play Nyan Cat sound", isOn: $settings.playSound)
                Toggle("Show on all displays", isOn: $settings.showOnAllDisplays)
            }

            Section("Calendars to Monitor") {
                ForEach(calendarManager.allCalendars, id: \.calendarIdentifier) { calendar in
                    Toggle(calendar.title, isOn: Binding(
                        get: { settings.enabledCalendarIdentifiers.contains(calendar.calendarIdentifier) },
                        set: { enabled in
                            if enabled {
                                settings.enabledCalendarIdentifiers.append(calendar.calendarIdentifier)
                            } else {
                                settings.enabledCalendarIdentifiers.removeAll { $0 == calendar.calendarIdentifier }
                            }
                        }
                    ))
                }
            }

            Section("Upcoming Meetings (next 30 min)") {
                if calendarManager.upcomingMeetings.isEmpty {
                    Text("No upcoming meetings detected")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(calendarManager.upcomingMeetings.sorted(by: { $0.startDate < $1.startDate })) { meeting in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(meeting.title)
                                    .fontWeight(.medium)
                                Spacer()
                                Text(meeting.formattedStartTime)
                                    .foregroundColor(.secondary)
                                    .font(.subheadline)
                            }
                            if let url = meeting.joinURL {
                                Text(url.absoluteString)
                                    .font(.caption)
                                    .foregroundColor(.accentColor)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                            } else {
                                Text("No join URL detected")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
                Button("Refresh") {
                    calendarManager.checkForUpcomingMeetings()
                }
            }

            Section("Testing") {
                Button("Trigger Test Overlay") {
                    OverlayWindowController.shared.show(meeting: Meeting(
                        title: "Daily Standup",
                        startDate: Date(),
                        joinURL: URL(string: "https://zoom.us"),
                        calendarIdentifier: ""
                    ))
                }
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(width: 480)
    }
}
