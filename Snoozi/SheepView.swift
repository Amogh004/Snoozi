import SwiftUI

/// A fluffy sheep with a face, ears, and legs. Sized and colored to stay
/// readable at small scale: warm, clearly-lit face against soft cream wool,
/// legs that cluster tightly under the body instead of splaying into
/// separate dashes when tucked mid-jump.
struct SheepView: View {
    var rotationX: Double = 0
    var rotationZ: Double = 0
    var legLength: CGFloat = 12 // shorter = tucked (jumping), longer = standing (idle)
    var facingRight: Bool = true

    private let woolLight = Color(red: 0.97, green: 0.96, blue: 0.93)
    private let woolShadow = Color(red: 0.82, green: 0.80, blue: 0.75)
    private let faceColor = Color(red: 0.86, green: 0.74, blue: 0.68)
    private let faceShadow = Color(red: 0.72, green: 0.60, blue: 0.56)
    private let eyeColor = Color(red: 0.16, green: 0.15, blue: 0.20)
    private let legColor = Color(red: 0.34, green: 0.32, blue: 0.34)

    var body: some View {
        ZStack {
            // Legs — pulled close together under the belly so tucking them
            // reads as "compact" rather than "four dashes flying apart."
            HStack(spacing: 6) {
                leg
                leg
                leg
                leg
            }
            .offset(x: -2, y: 16 + (16 - legLength) / 2)

            // Wool body
            ZStack {
                Circle().fill(woolShadow).frame(width: 26, height: 22).offset(x: -12, y: 3)
                Circle().fill(woolLight).frame(width: 28, height: 25).offset(x: -2, y: -4)
                Circle().fill(woolLight).frame(width: 24, height: 21).offset(x: 11, y: 1)
                Circle().fill(woolShadow).frame(width: 18, height: 15).offset(x: 3, y: 8)
            }

            // Head — face + ear grouped and offset together for a clean silhouette
            ZStack {
                Ellipse()
                    .fill(faceShadow)
                    .frame(width: 9, height: 12)
                    .rotationEffect(.degrees(-18))
                    .offset(x: 4, y: -12)

                Circle()
                    .fill(faceColor)
                    .frame(width: 15, height: 15)
                    .offset(x: 8, y: -2)

                Circle()
                    .fill(eyeColor)
                    .frame(width: 2.6, height: 2.6)
                    .offset(x: 11, y: -4)
            }
            .offset(x: 10)
        }
        .frame(width: 54, height: 36)
        .rotation3DEffect(.degrees(rotationX), axis: (x: 1, y: 0.3, z: 0), perspective: 0.6)
        .rotationEffect(.degrees(rotationZ))
        .scaleEffect(x: facingRight ? 1 : -1, y: 1)
    }

    private var leg: some View {
        RoundedRectangle(cornerRadius: 1)
            .fill(legColor)
            .frame(width: 2.8, height: legLength)
    }
}

#Preview {
    ZStack {
        Color(red: 0.04, green: 0.05, blue: 0.09).ignoresSafeArea()
        VStack(spacing: 30) {
            SheepView(legLength: 14)
            SheepView(rotationX: 20, rotationZ: -10, legLength: 6)
        }
    }
}
