import SwiftUI

// Renders Nyan Cat as a pixel-art grid using SwiftUI Canvas.
// No external assets required — all shapes are drawn as coloured rectangles.
struct NyanCatPixelView: View {
    let frame: Int

    private let spriteW = 40
    private let spriteH = 26

    var body: some View {
        Canvas { context, size in
            let px = min(size.width / CGFloat(spriteW), size.height / CGFloat(spriteH))

            func block(_ x: Int, _ y: Int, _ w: Int, _ h: Int, _ c: Color) {
                context.fill(
                    Path(CGRect(x: CGFloat(x) * px, y: CGFloat(y) * px,
                                width: CGFloat(w) * px, height: CGFloat(h) * px)),
                    with: .color(c)
                )
            }

            let B   = Color(white: 0.08)
            let G   = Color(white: 0.58)
            let LG  = Color(white: 0.78)
            let W   = Color.white
            let pnk = Color(red: 1.0, green: 0.62, blue: 0.71)
            let crm = Color(red: 1.0, green: 0.95, blue: 0.78)
            let nse = Color(red: 1.0, green: 0.50, blue: 0.62)
            let red = Color(red: 1.0, green: 0.20, blue: 0.20)
            let yel = Color(red: 1.0, green: 0.90, blue: 0.10)
            let cyn = Color(red: 0.20, green: 0.90, blue: 0.90)
            let mag = Color(red: 0.90, green: 0.20, blue: 0.90)

            // ── POP-TART BODY ────────────────────────────────────────────
            block(1, 7, 26, 11, pnk)           // pink fill
            block(0, 6, 28,  1, B)              // top outline
            block(0, 18, 28, 1, B)              // bottom outline
            block(0, 7,  1, 11, B)              // left outline
            block(27, 7, 1, 11, B)              // right outline

            // Cream frosting stripes
            block(1,  7, 26, 2, crm)
            block(1, 11, 26, 2, crm)
            block(1, 15, 26, 2, crm)

            // Sprinkles
            block(4,  10, 2, 2, red);  block(14,  9, 2, 2, yel)
            block(20, 10, 2, 2, cyn);  block( 7, 14, 2, 2, mag)
            block(17, 13, 2, 2, red);  block(24, 14, 2, 2, yel)
            block( 3, 17, 2, 2, cyn);  block(11, 17, 2, 2, mag)
            block(22,  9, 2, 2, yel);  block( 9, 10, 2, 2, cyn)

            // Gray fur strip top and bottom of pop-tart
            block(1,  6, 25, 1, G)
            block(1, 18, 25, 1, G)
            block(1, 19, 25, 1, G)
            block(1, 20, 25, 1, B)

            // ── CAT EARS ─────────────────────────────────────────────────
            block(27, 1, 3, 1, B)      // left ear tip (outline)
            block(27, 2, 3, 3, G)      // left ear gray
            block(28, 2, 1, 2, LG)     // left ear inner highlight
            block(33, 1, 3, 1, B)      // right ear tip (outline)
            block(33, 2, 3, 3, G)      // right ear gray
            block(34, 2, 1, 2, LG)     // right ear inner highlight

            // ── CAT HEAD ─────────────────────────────────────────────────
            block(25, 4, 13, 11, G)    // main gray fill
            block(26, 3, 11,  1, B)    // top outline
            block(24, 4,  1, 11, B)    // left outline
            block(38, 4,  1, 11, B)    // right outline
            block(26, 15, 11, 1, B)    // bottom outline

            // Light highlights (tabby suggestion)
            block(27, 4, 3, 3, LG)
            block(33, 4, 3, 3, LG)

            // Eyes
            block(27, 6, 3, 3, W)      // left eye white
            block(28, 7, 1, 2, B)      // left pupil
            block(33, 6, 3, 3, W)      // right eye white
            block(34, 7, 1, 2, B)      // right pupil

            // Nose and mouth
            block(30, 11, 2, 1, nse)
            block(28, 13, 1, 1, B)
            block(31, 13, 1, 1, B)

            // ── LEGS (change per frame for walk cycle) ───────────────────
            // Columns: back-left=4, back-right=9, front-left=17, front-right=22
            let legSets: [[(Int, Int, Int, Int)]] = [
                [(4,21,3,4), (9,21,3,4), (17,21,3,4), (22,21,3,4)], // all down
                [(4,21,3,2), (9,21,3,2), (17,21,3,4), (22,21,3,4)], // front down, back up
                [(4,21,3,4), (9,21,3,4), (17,21,3,2), (22,21,3,2)], // back down, front up
                [(4,21,3,2), (9,21,3,2), (17,21,3,2), (22,21,3,2)], // all tucked
            ]

            for (lx, ly, lw, lh) in legSets[frame % 4] {
                block(lx, ly,      lw, lh, G)  // leg gray
                block(lx, ly + lh, lw,  1, B)  // paw outline
            }
        }
        .aspectRatio(CGFloat(spriteW) / CGFloat(spriteH), contentMode: .fit)
    }
}
