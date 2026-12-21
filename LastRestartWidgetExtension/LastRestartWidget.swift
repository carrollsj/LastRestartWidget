import SwiftUI
import WidgetKit

struct LastRestartEntry: TimelineEntry {
    let date: Date
    let bootDate: Date
    let device: DeviceInfo
}

struct LastRestartProvider: TimelineProvider {
    func placeholder(in context: Context) -> LastRestartEntry {
        let now = Date()
        return LastRestartEntry(
            date: now,
            bootDate: Calendar.current.date(byAdding: .hour, value: -18, to: now) ?? now,
            device: .current
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (LastRestartEntry) -> Void) {
        completion(LastRestartEntry(date: Date(), bootDate: BootTime.lastRestartDate(), device: .current))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LastRestartEntry>) -> Void) {
        let now = Date()
        let bootDate = BootTime.lastRestartDate()
        let device = DeviceInfo.current
        let calendar = Calendar.current

        var entries: [LastRestartEntry] = []
        let recentlyBooted = now.timeIntervalSince(bootDate) < 3_600
        let stepMinutes = recentlyBooted ? 5 : 30
        let totalSteps = recentlyBooted ? 12 : 24

        for step in 0..<totalSteps {
            if let entryDate = calendar.date(byAdding: .minute, value: step * stepMinutes, to: now) {
                entries.append(LastRestartEntry(date: entryDate, bootDate: bootDate, device: device))
            }
        }

        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct LastRestartWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: LastRestartEntry

    var body: some View {
        switch family {
        case .systemMedium:
            mediumView
        #if os(iOS)
        case .accessoryRectangular:
            accessoryRectangularView
        case .accessoryInline:
            accessoryInlineView
        #endif
        default:
            smallView
        }
    }

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: entry.device.symbolName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text("LAST RESTART")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .tracking(0.4)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 0)

            Text(BootTime.shortDateString(for: entry.bootDate, relativeTo: entry.date))
                .font(.title3.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Text(BootTime.timeString(for: entry.bootDate))
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Spacer(minLength: 0)

            Text(BootTime.elapsedString(since: entry.bootDate, relativeTo: entry.date))
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var mediumView: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    Image(systemName: entry.device.symbolName)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text("\(entry.device.displayName.uppercased()) RESTART")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .tracking(0.4)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                Text(BootTime.mediumDateString(for: entry.bootDate))
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(BootTime.timeString(for: entry.bootDate))
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)

                Spacer(minLength: 0)
            }

            Spacer(minLength: 0)

            VStack(alignment: .trailing, spacing: 4) {
                Text("ELAPSED")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .tracking(0.4)
                Text(BootTime.elapsedString(since: entry.bootDate, relativeTo: entry.date))
                    .font(.title3.weight(.semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .containerBackground(.fill.tertiary, for: .widget)
    }

    #if os(iOS)
    private var accessoryRectangularView: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: entry.device.symbolName)
                Text("LAST RESTART")
                    .font(.caption2.weight(.semibold))
            }
            .foregroundStyle(.secondary)

            Text("\(BootTime.shortDateString(for: entry.bootDate, relativeTo: entry.date)), \(BootTime.timeString(for: entry.bootDate))")
                .font(.headline)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Text(BootTime.elapsedString(since: entry.bootDate, relativeTo: entry.date))
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .containerBackground(.clear, for: .widget)
    }

    private var accessoryInlineView: some View {
        Label(
            "Restarted \(BootTime.shortDateString(for: entry.bootDate, relativeTo: entry.date)) \(BootTime.timeString(for: entry.bootDate))",
            systemImage: entry.device.symbolName
        )
    }
    #endif
}

struct LastRestartWidget: Widget {
    let kind = "LastRestartWidget"

    private var supportedFamilies: [WidgetFamily] {
        #if os(iOS)
        return [.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline]
        #else
        return [.systemSmall, .systemMedium]
        #endif
    }

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LastRestartProvider()) { entry in
            LastRestartWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Last Restart")
        .description("Shows the last time this device restarted.")
        .supportedFamilies(supportedFamilies)
    }
}

@main
struct LastRestartWidgetBundle: WidgetBundle {
    var body: some Widget {
        LastRestartWidget()
    }
}
