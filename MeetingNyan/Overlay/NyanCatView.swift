import SwiftUI
import Combine

struct NyanCatView: View {
    @ObservedObject private var settings = AppSettings.shared

    @State private var xPosition: CGFloat = 0
    @State private var yPosition: CGFloat = 0
    @State private var currentFrame: Int = 0
    @State private var rainbowTrailLength: CGFloat = 0
    @State private var ready = false

    private let totalFrames = 12
    private let frameTimer = Timer.publish(every: 0.06, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            let catSize = CGSize(
                width: 100 * settings.nyanCatScale,
                height: 60 * settings.nyanCatScale
            )

            ZStack(alignment: .leading) {
                RainbowTrailView(length: rainbowTrailLength, height: catSize.height * 0.6)
                    .position(x: xPosition - rainbowTrailLength / 2, y: yPosition)

                NyanCatSpriteView(currentFrame: currentFrame)
                    .frame(width: catSize.width, height: catSize.height)
                    .position(x: xPosition, y: yPosition)
            }
            .onAppear {
                let margin = catSize.height * 2
                yPosition = CGFloat.random(in: margin...(geo.size.height - margin))
                xPosition = -catSize.width

                let totalDistance = geo.size.width + catSize.width * 2
                let duration = totalDistance / settings.nyanCatSpeed

                withAnimation(.linear(duration: duration)) {
                    xPosition = geo.size.width + catSize.width
                    rainbowTrailLength = totalDistance
                }
            }
            .onReceive(frameTimer) { _ in
                currentFrame = (currentFrame + 1) % totalFrames
            }
        }
        .ignoresSafeArea()
    }
}

struct NyanCatSpriteView: View {
    let currentFrame: Int

    var body: some View {
        if let image = NSImage(named: "nyan_\(currentFrame)") {
            Image(nsImage: image)
                .resizable()
                .interpolation(.none)
                .scaledToFit()
        } else {
            EmojiNyanCatView(frame: currentFrame)
        }
    }
}

struct EmojiNyanCatView: View {
    let frame: Int

    private let legFrames = ["🐾", "　", "🐾", "　"]
    private let bodyOffsets: [CGFloat] = [0, -2, 0, 2]

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Text("🍰")
                    .font(.system(size: 48))
                    .offset(y: bodyOffsets[frame % 4])
                Text("😺")
                    .font(.system(size: 28))
                    .offset(x: 18, y: bodyOffsets[frame % 4] - 4)
            }
            Text(legFrames[frame % 4])
                .font(.system(size: 16))
        }
    }
}

struct RainbowTrailView: View {
    let length: CGFloat
    let height: CGFloat

    private let colors: [Color] = [
        Color(red: 1.0, green: 0.0, blue: 0.0),
        Color(red: 1.0, green: 0.5, blue: 0.0),
        Color(red: 1.0, green: 1.0, blue: 0.0),
        Color(red: 0.0, green: 0.8, blue: 0.0),
        Color(red: 0.0, green: 0.4, blue: 1.0),
        Color(red: 0.5, green: 0.0, blue: 1.0),
    ]

    var body: some View {
        VStack(spacing: 2) {
            ForEach(colors.indices, id: \.self) { i in
                Rectangle()
                    .fill(colors[i])
                    .frame(width: length, height: height / CGFloat(colors.count))
            }
        }
        .frame(width: length, height: height)
    }
}
