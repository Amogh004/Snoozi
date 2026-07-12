import SwiftUI
import UserNotifications

/// Lets the bedtime reminder still show as a banner if the app happens to
/// be open when it fires (otherwise foreground notifications are silent by default).
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }
}

/// Swaps between IntroView and ContentView with a soft crossfade. This is
/// the actual root view now — SnooziApp points here instead of straight to
/// ContentView.
struct RootView: View {
    @State private var showingIntro = true
    private let notificationDelegate = NotificationDelegate()

    var body: some View {
        ZStack {
            if showingIntro {
                IntroView {
                    withAnimation(.easeInOut(duration: 0.45)) {
                        showingIntro = false
                    }
                }
                .transition(.opacity)
            } else {
                ContentView()
                    .transition(.opacity)
            }
        }
        .onAppear {
            UNUserNotificationCenter.current().delegate = notificationDelegate
        }
    }
}

#Preview {
    RootView()
}
