import UIKit

/// Centralizes haptics and keeps generators "prepared" so the very first tap
/// feels instant instead of having a cold-start lag (this is what makes haptics
/// in polished apps feel tactile rather than reactive).
final class HapticManager {
    static let shared = HapticManager()

    private let tapGenerator = UIImpactFeedbackGenerator(style: .soft)
    private let milestoneGenerator = UINotificationFeedbackGenerator()

    private init() {
        tapGenerator.prepare()
        milestoneGenerator.prepare()
    }

    /// Fired on every single sheep count.
    func tap() {
        tapGenerator.impactOccurred(intensity: 0.7)
        tapGenerator.prepare() // re-arm immediately for the next tap
    }

    /// Fired every 10th sheep — a slightly richer pulse so long sessions
    /// have some texture instead of feeling identical every time.
    func milestone() {
        milestoneGenerator.notificationOccurred(.success)
        milestoneGenerator.prepare()
    }
}
