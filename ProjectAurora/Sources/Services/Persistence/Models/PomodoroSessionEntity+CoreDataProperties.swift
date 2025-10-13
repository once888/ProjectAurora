import CoreData
import Foundation

extension PomodoroSessionEntity {
    @NSManaged public var id: UUID?
    @NSManaged public var occurredAt: Date?
    @NSManaged public var durationMinutes: Int16
    @NSManaged public var wasCompleted: Bool
    @NSManaged public var task: TaskEntity?
}
