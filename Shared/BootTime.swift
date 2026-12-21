import Darwin
import Foundation

enum BootTime {
    /// Returns the exact wall-clock date when macOS last booted using `kern.boottime`.
    /// Unlike `ProcessInfo.processInfo.systemUptime`, this remains accurate across sleep/wake cycles.
    static func lastRestartDate() -> Date {
        var tv = timeval()
        var size = MemoryLayout<timeval>.stride
        var mib: [Int32] = [CTL_KERN, KERN_BOOTTIME]

        if sysctl(&mib, 2, &tv, &size, nil, 0) == 0, tv.tv_sec > 0 {
            let timestamp = TimeInterval(tv.tv_sec) + TimeInterval(tv.tv_usec) / 1_000_000.0
            return Date(timeIntervalSince1970: timestamp)
        }

        return Date().addingTimeInterval(-ProcessInfo.processInfo.systemUptime)
    }

    /// Formats a short, human-friendly date such as "Today", "Yesterday", or "Dec 18".
    static func shortDateString(for bootDate: Date, relativeTo now: Date = Date(), calendar: Calendar = .current) -> String {
        if calendar.isDate(bootDate, inSameDayAs: now) {
            return "Today"
        }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
           calendar.isDate(bootDate, inSameDayAs: yesterday) {
            return "Yesterday"
        }
        let sameYear = calendar.component(.year, from: bootDate) == calendar.component(.year, from: now)
        if sameYear {
            return bootDate.formatted(.dateTime.month(.abbreviated).day())
        }
        return bootDate.formatted(.dateTime.month(.abbreviated).day().year())
    }

    /// Formats a fuller date for wider layouts such as "Friday, Dec 18, 2026".
    static func mediumDateString(for bootDate: Date) -> String {
        bootDate.formatted(.dateTime.weekday(.wide).month(.abbreviated).day().year())
    }

    /// Formats the local clock time, e.g. "9:42 AM".
    static func timeString(for bootDate: Date) -> String {
        bootDate.formatted(date: .omitted, time: .shortened)
    }

    /// Formats elapsed wall-clock time since boot, e.g. "3d 5h ago" or "14m ago".
    static func elapsedString(since bootDate: Date, relativeTo now: Date = Date()) -> String {
        let interval = max(0, Int(now.timeIntervalSince(bootDate)))
        let days = interval / 86_400
        let hours = (interval % 86_400) / 3_600
        let minutes = (interval % 3_600) / 60

        if days > 0 {
            return hours > 0 ? "\(days)d \(hours)h ago" : "\(days)d ago"
        }
        if hours > 0 {
            return minutes > 0 ? "\(hours)h \(minutes)m ago" : "\(hours)h ago"
        }
        if minutes > 0 {
            return "\(minutes)m ago"
        }
        return "Just now"
    }
}
