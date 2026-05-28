import SwiftUI

struct OverlayView: View {
    let meeting: Meeting
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.clear
            StarFieldView()
            NyanCatView()
            MeetingHUDView(meeting: meeting, onDismiss: onDismiss)
        }
    }
}

struct MeetingHUDView: View {
    let meeting: Meeting
    let onDismiss: () -> Void

    @State private var pulse = false

    var body: some View {
        VStack(spacing: 20) {
            Text("Meeting Starting Now")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.8))

            Text(meeting.title)
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 2)

            Text(meeting.formattedStartTime)
                .font(.system(size: 22, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.7))

            HStack(spacing: 16) {
                if let url = meeting.joinURL {
                    Button {
                        NSWorkspace.shared.open(url)
                        onDismiss()
                    } label: {
                        Text("Join Meeting")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.green)
                                    .shadow(color: .green.opacity(0.6), radius: pulse ? 20 : 8)
                            )
                    }
                    .buttonStyle(.plain)
                    .scaleEffect(pulse ? 1.05 : 1.0)
                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: pulse)
                }

                Button(action: onDismiss) {
                    Text("Dismiss")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.15))
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(40)
        .background {
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.25), lineWidth: 1)
                )
        }
        .onAppear { pulse = true }
    }
}
