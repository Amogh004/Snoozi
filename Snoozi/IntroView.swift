import SwiftUI

/// A brief, in-app intro — NOT the system launch screen (that one is
/// intentionally instantaneous by Apple's own design guidance, and shouldn't
/// be held open artificially). This is a real SwiftUI view shown for a short
/// moment after the app has already launched, fully within our control.
struct IntroView: View {
    var onFinished: () -> Void

    @State private var titleOpacity: Double = 0
    @State private var markOpacity: Double = 0
    @State private var markScale: CGFloat = 0.92

    var body: some View {
        ZStack {
            StarsBackground()

            VStack(spacing: 18) {
                Text("Snoozi")
                    .font(.system(size: 34, weight: .medium, design: .rounded))
                    .foregroundColor(Color(red: 0.91, green: 0.89, blue: 0.82))
                    .opacity(titleOpacity)

                ZStack {
                    SheepView(legLength: 14)
                        .offset(x: -18, y: -14)
                    WoodenFence()
                        .scaleEffect(0.75)
                }
                .frame(width: 160, height: 70)
                .opacity(markOpacity)
                .scaleEffect(markScale)
            }
        }
        .onAppear { animateIn() }
        .onTapGesture { finish() }
    }

    private func animateIn() {
        withAnimation(.easeOut(duration: 0.5)) {
            titleOpacity = 1
        }
        withAnimation(.easeOut(duration: 0.6).delay(0.15)) {
            markOpacity = 1
            markScale = 1.0
        }
        // Auto-dismiss after a short, deliberate pause — long enough to
        // actually register, short enough not to feel like a stall.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            finish()
        }
    }

    private func finish() {
        onFinished()
    }
}

#Preview {
    IntroView(onFinished: {})
}
