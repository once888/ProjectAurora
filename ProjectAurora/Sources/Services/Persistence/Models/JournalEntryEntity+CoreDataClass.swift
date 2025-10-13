import CoreData

@objc(JournalEntryEntity)
final class JournalEntryEntity: NSManagedObject {
    @nonobjc class func fetchRequest() -> NSFetchRequest<JournalEntryEntity> {
        NSFetchRequest<JournalEntryEntity>(entityName: "JournalEntryEntity")
    }
}
