import Foundation

/// Domain model for a single productivity task.
/// Conforms to `Codable` so tasks can be persisted to disk or synced across devices.
struct AuroraTask: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var isCompleted: Bool = false
    var completedAt: Date?
    var focusDurationMinutes: Int = 25
    var completedPomodoros: Int = 0
    var targetPomodoros: Int = 1

    init(
        id: UUID = UUID(),
        title: String,
        isCompleted: Bool = false,
        completedAt: Date? = nil,
        focusDurationMinutes: Int = 25,
        completedPomodoros: Int = 0,
        targetPomodoros: Int = 1
    ) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.focusDurationMinutes = max(5, focusDurationMinutes)
        self.completedPomodoros = max(0, completedPomodoros)
        self.targetPomodoros = max(1, targetPomodoros)
    }
}

extension AuroraTask {
    /// Seed data used by previews and the initial app experience.
    static let sampleData: [AuroraTask] = [
        AuroraTask(title: "写下今天的三件事", focusDurationMinutes: 25, targetPomodoros: 1),
        AuroraTask(title: "梳理项目待跟进事项", focusDurationMinutes: 30, targetPomodoros: 2)
    ]
}
