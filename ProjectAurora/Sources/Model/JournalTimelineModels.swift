import Foundation

struct JournalTimelineSection: Identifiable, Hashable {
    let date: Date
    let entries: [JournalEntry]

    var id: String {
        JournalTimelineSection.cacheFormatter.string(from: date)
    }

    var headerTitle: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "今天"
        } else if calendar.isDateInYesterday(date) {
            return "昨天"
        } else {
            return JournalTimelineSection.displayFormatter.string(from: date)
        }
    }

    var formattedDateLine: String {
        JournalTimelineSection.detailFormatter.string(from: date)
    }

    var totalWordCount: Int {
        entries.reduce(0) { $0 + $1.wordCount }
    }

    var tagCloud: [String] {
        Array(Set(entries.flatMap { $0.tags })).sorted()
    }

    private static let cacheFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd"
        return formatter
    }()

    private static let displayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    private static let detailFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "EEEE · MMM d"
        return formatter
    }()
}
