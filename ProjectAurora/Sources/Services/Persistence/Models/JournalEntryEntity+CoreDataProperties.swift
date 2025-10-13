import CoreData
import Foundation

extension JournalEntryEntity {
    @NSManaged public var id: UUID?
    @NSManaged public var title: String?
    @NSManaged public var body: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var lastEditedAt: Date?
    @NSManaged public var mood: String?
    @NSManaged public var tags: String?
    @NSManaged public var isPinned: Bool
}
