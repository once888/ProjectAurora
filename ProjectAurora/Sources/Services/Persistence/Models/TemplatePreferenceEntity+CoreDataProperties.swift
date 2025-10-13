import CoreData
import Foundation

extension TemplatePreferenceEntity {
    @NSManaged public var id: UUID?
    @NSManaged public var selectedTemplate: String?
    @NSManaged public var selectedVariantID: String?
    @NSManaged public var reminderHour: Int16
    @NSManaged public var reminderMinute: Int16
    @NSManaged public var extraSettings: Data?
    @NSManaged public var createdAt: Date?
    @NSManaged public var updatedAt: Date?
}
