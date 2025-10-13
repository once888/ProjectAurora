import CoreData
import Foundation

extension TaskEntity {
    @NSManaged public var id: UUID?
    @NSManaged public var title: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var completedAt: Date?
    @NSManaged public var focusDuration: Int16
    @NSManaged public var completedPomodoros: Int16
    @NSManaged public var targetPomodoros: Int16
    @NSManaged public var isCompleted: Bool
    @NSManaged public var orderIndex: Int16
    @NSManaged public var sessions: NSSet?
}

// MARK: Generated accessors for sessions
extension TaskEntity {
    @objc(addSessionsObject:)
    @NSManaged func addToSessions(_ value: PomodoroSessionEntity)

    @objc(removeSessionsObject:)
    @NSManaged func removeFromSessions(_ value: PomodoroSessionEntity)

    @objc(addSessions:)
    @NSManaged func addToSessions(_ values: NSSet)

    @objc(removeSessions:)
    @NSManaged func removeFromSessions(_ values: NSSet)
}
