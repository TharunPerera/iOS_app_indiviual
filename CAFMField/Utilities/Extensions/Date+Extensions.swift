
import Foundation

extension Date {
    /// "15 Mar 2025, 10:30 AM"
    var formatted12h: String {
        let f = DateFormatter()
        f.dateFormat = "dd MMM yyyy, h:mm a"
        return f.string(from: self)
    }

    /// "15 Mar 2025"
    var formattedDate: String {
        let f = DateFormatter()
        f.dateFormat = "dd MMM yyyy"
        return f.string(from: self)
    }

    /// "10:30 AM"
    var formattedTime: String {
        let f = DateFormatter()
        f.dateFormat = "h:mm a"
        return f.string(from: self)
    }

    /// "2 hours ago" / "yesterday"
    var relativeFormatted: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }

    /// Minutes elapsed since this date
    func minutesSince(_ other: Date) -> Double {
        return self.timeIntervalSince(other) / 60.0
    }
}

extension Optional where Wrapped == Date {
    var displayString: String {
        guard let date = self else { return "—" }
        return date.formatted12h
    }
}
