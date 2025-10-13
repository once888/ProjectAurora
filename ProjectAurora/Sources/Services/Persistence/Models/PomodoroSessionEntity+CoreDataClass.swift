import CoreData

@objc(PomodoroSessionEntity)
final class PomodoroSessionEntity: NSManagedObject {
    @nonobjc class func fetchRequest() -> NSFetchRequest<PomodoroSessionEntity> {
        NSFetchRequest<PomodoroSessionEntity>(entityName: "PomodoroSessionEntity")
    }
}
