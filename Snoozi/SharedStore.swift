import Foundation

/// Shared persistence between the main app and the widget, via an App Group.
/// Both the app target AND the widget extension target must have the SAME
/// App Group ID added under Signing & Capabilities — see setup notes.
enum SharedStore {
    // ⚠️ Replace with your own App Group ID (must match Xcode exactly,
    // e.g. "group.com.yourname.snoozi") — see setup steps.
    static let appGroupID = "group.com.yourname.snoozi"

    private enum Keys {
        static let count = "snoozi.count"
        static let dateString = "snoozi.date"
    }

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? .standard
    }

    private static func todayString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    static func save(count: Int) {
        defaults.set(count, forKey: Keys.count)
        defaults.set(todayString(), forKey: Keys.dateString)
    }

    /// isToday tells the caller whether this count is "still counting tonight"
    /// or a frozen leftover from a previous day (i.e. "last night").
    static func load() -> (count: Int, isToday: Bool) {
        let count = defaults.integer(forKey: Keys.count)
        let savedDate = defaults.string(forKey: Keys.dateString) ?? ""
        return (count, savedDate == todayString())
    }
}
