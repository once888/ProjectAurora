import CoreData

@objc(TemplatePreferenceEntity)
final class TemplatePreferenceEntity: NSManagedObject {
    @nonobjc class func fetchRequest() -> NSFetchRequest<TemplatePreferenceEntity> {
        NSFetchRequest<TemplatePreferenceEntity>(entityName: "TemplatePreferenceEntity")
    }
}
