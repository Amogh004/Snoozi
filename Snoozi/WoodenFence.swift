import SwiftUI

/// A simple wooden fence — two posts and a double rail, styled in muted,
/// desaturated wood tones so it reads as "wooden fence" without breaking
/// the dark, calm night palette the rest of the app uses.
struct WoodenFence: View {
    private let postColor = Color(red: 0.36, green: 0.28, blue: 0.22)
    private let railColor = Color(red: 0.42, green: 0.33, blue: 0.26)
    private let grain = Color(red: 0.26, green: 0.20, blue: 0.16)

    var body: some View {
        ZStack {
            // Posts
            HStack {
                post
                Spacer()
                post
            }

            // Rails
            VStack(spacing: 10) {
                rail
                rail
            }
        }
        .frame(width: 150, height: 44)
    }

    private var post: some View {
        RoundedRectangle(cornerRadius: 1.5)
            .fill(postColor)
            .frame(width: 6, height: 44)
            .overlay(
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(grain)
                    .frame(width: 1, height: 44)
            )
    }

    private var rail: some View {
        RoundedRectangle(cornerRadius: 1.5)
            .fill(railColor)
            .frame(height: 5)
            .overlay(
                HStack(spacing: 18) {
                    ForEach(0..<6, id: \.self) { _ in
                        Rectangle().fill(grain).frame(width: 0.5)
                    }
                }
            )
    }
}

#Preview {
    ZStack {
        Color(red: 0.04, green: 0.05, blue: 0.09).ignoresSafeArea()
        WoodenFence()
    }
}
