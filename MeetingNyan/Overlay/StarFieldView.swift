import SwiftUI

struct StarFieldView: View {
    private struct Star {
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let phase: Double  // unique twinkling phase per star
    }

    @State private var stars: [Star] = (0..<80).map { _ in
        Star(
            x: CGFloat.random(in: 0...1),
            y: CGFloat.random(in: 0...1),
            size: CGFloat.random(in: 1...3),
            phase: Double.random(in: 0...(2 * .pi))
        )
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                for star in stars {
                    let twinkle = (sin(t * 1.8 + star.phase) + 1) / 2
                    let alpha = 0.15 + twinkle * 0.85
                    let rect = CGRect(
                        x: star.x * size.width,
                        y: star.y * size.height,
                        width: star.size,
                        height: star.size
                    )
                    context.fill(Path(rect), with: .color(.white.opacity(alpha)))
                }
            }
        }
        .ignoresSafeArea()
    }
}
