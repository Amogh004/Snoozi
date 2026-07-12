import WidgetKit
import SwiftUI

struct SnooziEntry: TimelineEntry {
    let date: Date
    let count: Int
    let isToday: Bool
}

struct SnooziProvider: TimelineProvider {
    func placeholder(in context: Context) -> SnooziEntry {
        SnooziEntry(date: Date(), count: 12, isToday: true)
    }

    func getSnapshot(in context: Context, completion: @escaping (SnooziEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SnooziEntry>) -> Void) {
        let entry = currentEntry()
        // Reload again right after local midnight so the label flips from
        // "counted tonight" to "last night" even if the app isn't opened.
        let midnight = Calendar.current.nextDate(
            after: Date(),
            matching: DateComponents(hour: 0, minute: 0),
            matchingPolicy: .nextTime
        ) ?? Date().addingTimeInterval(3600)
        let timeline = Timeline(entries: [entry], policy: .after(midnight))
        completion(timeline)
    }

    private func currentEntry() -> SnooziEntry {
        let (count, isToday) = SharedStore.load()
        return SnooziEntry(date: Date(), count: count, isToday: isToday)
    }
}

struct SnooziWidgetView: View {
    var entry: SnooziEntry

    private let bg = Color(red: 0.05, green: 0.06, blue: 0.11)
    private let cream = Color(red: 0.91, green: 0.89, blue: 0.82)
    private let mutedText = Color(red: 0.45, green: 0.48, blue: 0.62)

    var body: some View {
        VStack(spacing: 4) {
            Text(entry.isToday ? "COUNTED TONIGHT" : "LAST NIGHT")
                .font(.system(size: 9, weight: .medium))
                .tracking(1)
                .foregroundColor(mutedText)
            Text("\(entry.count)")
                .font(.system(size: 34, weight: .medium, design: .rounded))
                .foregroundColor(cream)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(for: .widget) {
            bg
        }
    }
}

@main
struct SnooziWidget: Widget {
    let kind: String = "SnooziWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnooziProvider()) { entry in
            SnooziWidgetView(entry: entry)
        }
        .configurationDisplayName("Snoozi")
        .description("Shows how many sheep you've counted.")
        .supportedFamilies([.systemSmall])
    }
}
