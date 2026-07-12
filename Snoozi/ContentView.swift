import SwiftUI
import WidgetKit

struct ContentView: View {
    @State private var sheepCount: Int = 0
    @State private var jumpTrigger: Int = 0
    @State private var isPressed: Bool = false
    @State private var showingSettings: Bool = false
    @State private var hintPulse: Bool = false

    private let cream = Color(red: 0.91, green: 0.89, blue: 0.82)
    private let mutedText = Color(red: 0.34, green: 0.37, blue: 0.50)
    private let dimText = Color(red: 0.24, green: 0.27, blue: 0.41)

    var body: some View {
        ZStack {
            StarsBackground()

            RadialGradient(
                colors: [.clear, .black.opacity(0.35)],
                center: .center,
                startRadius: 260,
                endRadius: 460
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer().frame(height: 52)

                Text(currentTime())
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(dimText)

                Spacer()

                VStack(spacing: 6) {
                    Text("COUNTED TONIGHT")
                        .font(.system(size: 11, weight: .medium))
                        .tracking(1.5)
                        .foregroundColor(mutedText)

                    Text("\(sheepCount)")
                        .font(.system(size: 80, weight: .medium, design: .rounded))
                        .foregroundColor(cream)
                        .shadow(color: cream.opacity(0.25), radius: 18)
                        .contentTransition(.numericText())
                        .animation(.easeOut(duration: 0.2), value: sheepCount)
                }

                Spacer().frame(height: 60)

                SheepScene(jumpTrigger: $jumpTrigger)

                Spacer().frame(height: 36)

                Text("tap to count")
                    .font(.system(size: 11, design: .rounded))
                    .foregroundColor(dimText)
                    .opacity(hintPulse ? 1.0 : 0.5)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                            hintPulse = true
                        }
                    }

                Spacer()
                Spacer().frame(height: 44)
            }
            .scaleEffect(isPressed ? 0.985 : 1.0)
            .animation(.easeOut(duration: 0.12), value: isPressed)

            VStack {
                HStack {
                    Spacer()
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 16, weight: .light))
                            .foregroundColor(dimText)
                            .padding(10)
                    }
                }
                Spacer()
            }
            .padding(.top, 8)
            .padding(.trailing, 8)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            countSheep()
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
        .onAppear {
            loadTodayCount()
        }
    }

    private func countSheep() {
        sheepCount += 1
        jumpTrigger += 1

        HapticManager.shared.tap()
        if sheepCount % 10 == 0 {
            HapticManager.shared.milestone()
        }

        SoundManager.shared.playTapSound()

        SharedStore.save(count: sheepCount)
        WidgetCenter.shared.reloadTimelines(ofKind: "SnooziWidget")
    }

    private func loadTodayCount() {
        let loaded = SharedStore.load()
        sheepCount = loaded.isToday ? loaded.count : 0
    }

    private func currentTime() -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: Date())
    }
}

#Preview {
    ContentView()
}
