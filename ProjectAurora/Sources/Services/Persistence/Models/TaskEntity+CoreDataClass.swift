import CoreData

@objc(TaskEntity)
final class TaskEntity: NSManagedObject {
    @nonobjc class func fetchRequest() -> NSFetchRequest<TaskEntity> {
        NSFetchRequest<TaskEntity>(entityName: "TaskEntity")
    }
}
