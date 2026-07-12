import SwiftUI

/// Night sky background with a very slow, almost imperceptible gradient drift.
/// Fully static screens read as "dead" — a barely-there motion like this is what
/// makes minimal UI (Whoop, Mist, etc.) feel calm rather than inert.
struct StarsBackground: View {
    private struct Star: Identifiable {
        let id = UUID()
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let opacity: Double
    }

    @State private var breathe = false

    private let stars: [Star] = (0..<24).map { _ in
        Star(
            x: CGFloat.random(in: 0...1),
            y: CGFloat.random(in: 0...0.55),
            size: CGFloat.random(in: 1...2),
            opacity: Double.random(in: 0.15...0.55)
        )
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                RadialGradient(
                    colors: [
                        Color(red: breathe ? 0.07 : 0.06, green: breathe ? 0.08 : 0.07, blue: breathe ? 0.17 : 0.15),
                        Color(red: 0.04, green: 0.05, blue: 0.09)
                    ],
                    center: .init(x: 0.5, y: 0.18),
                    startRadius: 10,
                    endRadius: 420
                )
                .ignoresSafeArea()

                ForEach(stars) { star in
                    Circle()
                        .fill(Color(red: 0.90, green: 0.89, blue: 0.82))
                        .frame(width: star.size, height: star.size)
                        .opacity(star.opacity)
                        .position(x: star.x * geo.size.width, y: star.y * geo.size.height)
                }
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true)) {
                    breathe.toggle()
                }
            }
        }
    }
}

#Preview {
    StarsBackground()
}
