import SwiftUI

/// The whole fence + sheep interaction as a state machine, matching a real
/// "sheep waits at the fence" flow:
///   idle (standing, breathing) → tap → jump (arc over fence, vanish)
///   → brief pause → next sheep fades in at idle position, standing, waiting.
///
/// If taps come in faster than the animation, they're queued (not dropped and
/// not stacked into overlapping sheep) so it always reads as "one sheep, one
/// fence, one at a time."
struct SheepScene: View {
    @Binding var jumpTrigger: Int

    @State private var xOffset: CGFloat = -100
    @State private var yOffset: CGFloat = 0
    @State private var rotationZ: Double = 0
    @State private var rotationX: Double = 0
    @State private var legLength: CGFloat = 14
    @State private var opacity: Double = 0
    @State private var isJumping: Bool = false
    @State private var pendingJumps: Int = 0
    @State private var idleBob: Bool = false

    // Contact shadow — the single detail that sells "the sheep is above the
    // ground" rather than "the sheep is a flat sprite sliding sideways."
    @State private var shadowScale: CGFloat = 1.0
    @State private var shadowOpacity: Double = 0.28

    var body: some View {
        ZStack {
            Ellipse()
                .fill(Color.black)
                .frame(width: 30, height: 7)
                .scaleEffect(shadowScale)
                .opacity(shadowOpacity)
                .offset(x: xOffset, y: 20)
                .blur(radius: 2.5)

            SheepView(
                rotationX: rotationX,
                rotationZ: rotationZ,
                legLength: legLength,
                facingRight: true
            )
            .offset(x: xOffset, y: yOffset + (idleBob && !isJumping ? -3 : 0))
            .opacity(opacity)
            .animation(
                idleBob && !isJumping
                    ? .easeInOut(duration: 1.8).repeatForever(autoreverses: true)
                    : .default,
                value: idleBob
            )

            WoodenFence()
        }
        .frame(width: 260, height: 90)
        .onAppear {
            opacity = 1
            idleBob = true
        }
        .onChange(of: jumpTrigger) { _ in
            triggerJump()
        }
    }

    private func triggerJump() {
        if isJumping {
            pendingJumps += 1
        } else {
            jump()
        }
    }

    private func jump() {
        isJumping = true

        // Launch — rising toward the fence, shadow shrinks and fades with height
        withAnimation(.timingCurve(0.32, 0.94, 0.6, 1.0, duration: 0.28)) {
            xOffset = -15
            yOffset = -42
            rotationZ = -10
            rotationX = 18
            legLength = 6
            shadowScale = 0.45
            shadowOpacity = 0.12
        }

        // Landing — clearly PAST the right fence post (post sits around x=72,
        // so landing at 100 guarantees it reads as "cleared the fence")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.26) {
            withAnimation(.interpolatingSpring(stiffness: 210, damping: 15)) {
                xOffset = 100
                yOffset = 0
                rotationZ = 8
                rotationX = -12
                shadowScale = 1.0
                shadowOpacity = 0.28
            }
        }

        // Hold briefly, fully visible, standing past the fence — gives the
        // eye time to actually register "it crossed" before it vanishes
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.68) {
            withAnimation(.easeIn(duration: 0.22)) {
                xOffset = 130
                opacity = 0
                shadowOpacity = 0
            }
        }

        // Reset off-stage, brief pause, next sheep fades in standing at the fence
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.98) {
            xOffset = -100
            yOffset = 0
            rotationZ = 0
            rotationX = 0
            legLength = 14
            shadowScale = 1.0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.18) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                opacity = 1
                shadowOpacity = 0.28
            }
            isJumping = false

            if pendingJumps > 0 {
                pendingJumps -= 1
                jump()
            }
        }
    }
}

#Preview {
    ZStack {
        Color(red: 0.04, green: 0.05, blue: 0.09).ignoresSafeArea()
        SheepScene(jumpTrigger: .constant(0))
    }
}
