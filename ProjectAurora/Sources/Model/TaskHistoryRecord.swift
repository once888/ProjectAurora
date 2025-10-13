import Foundation

/// Represents a single Pomodoro session outcome for a task.
struct TaskHistoryRecord: Identifiable, Codable, Hashable {
    enum Status: String, Codable {
        case completed
        case unfinished

        var displayName: String {
            switch self {
            case .completed: return "已完成"
            case .unfinished: return "未完成"
            }
        }

        var symbolName: String {
            switch self {
            case .completed: return "checkmark.seal.fill"
            case .unfinished: return "exclamationmark.circle"
            }
        }
    }

    let id: UUID
    let taskID: UUID
    let title: String
    let occurredAt: Date
    let durationMinutes: Int
    let pomodoroCount: Int
    let status: Status

    init(
        id: UUID = UUID(),
        taskID: UUID,
        title: String,
        occurredAt: Date = Date(),
        durationMinutes: Int,
        pomodoroCount: Int,
        status: Status
    ) {
        self.id = id
        self.taskID = taskID
        self.title = title
        self.occurredAt = occurredAt
        self.durationMinutes = durationMinutes
        self.pomodoroCount = pomodoroCount
        self.status = status
    }
}

/// Convenience wrapper used by the Explore tab to display grouped results.
struct TaskHistorySection: Identifiable, Hashable {
    let date: Date
    let records: [TaskHistoryRecord]

    var id: String {
        TaskHistorySection.dateFormatter.string(from: date)
    }

    var completedRecords: [TaskHistoryRecord] {
        records.filter { $0.status == .completed }
    }

    var unfinishedRecords: [TaskHistoryRecord] {
        records.filter { $0.status == .unfinished }
    }

    var headerTitle: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "今天"
        } else if calendar.isDateInYesterday(date) {
            return "昨天"
        } else {
            return TaskHistorySection.displayFormatter.string(from: date)
        }
    }

    private static let dateFormatter: DateFormatter = {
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
}
