import CoreData

enum CoreDataModel {
    static let shared: NSManagedObjectModel = {
        let model = NSManagedObjectModel()

        let journalEntity = NSEntityDescription()
        journalEntity.name = "JournalEntryEntity"
        journalEntity.managedObjectClassName = NSStringFromClass(JournalEntryEntity.self)

        let templateEntity = NSEntityDescription()
        templateEntity.name = "TemplatePreferenceEntity"
        templateEntity.managedObjectClassName = NSStringFromClass(TemplatePreferenceEntity.self)

        // MARK: JournalEntryEntity attributes
        let entryID = NSAttributeDescription()
        entryID.name = "id"
        entryID.attributeType = .UUIDAttributeType
        entryID.isOptional = false

        let entryTitle = NSAttributeDescription()
        entryTitle.name = "title"
        entryTitle.attributeType = .stringAttributeType
        entryTitle.isOptional = false

        let entryBody = NSAttributeDescription()
        entryBody.name = "body"
        entryBody.attributeType = .stringAttributeType
        entryBody.isOptional = true
        entryBody.defaultValue = ""

        let entryCreatedAt = NSAttributeDescription()
        entryCreatedAt.name = "createdAt"
        entryCreatedAt.attributeType = .dateAttributeType
        entryCreatedAt.isOptional = false

        let entryLastEditedAt = NSAttributeDescription()
        entryLastEditedAt.name = "lastEditedAt"
        entryLastEditedAt.attributeType = .dateAttributeType
        entryLastEditedAt.isOptional = true

        let entryMood = NSAttributeDescription()
        entryMood.name = "mood"
        entryMood.attributeType = .stringAttributeType
        entryMood.isOptional = true

        let entryTags = NSAttributeDescription()
        entryTags.name = "tags"
        entryTags.attributeType = .stringAttributeType
        entryTags.isOptional = true

        let entryIsPinned = NSAttributeDescription()
        entryIsPinned.name = "isPinned"
        entryIsPinned.attributeType = .booleanAttributeType
        entryIsPinned.isOptional = false
        entryIsPinned.defaultValue = NSNumber(value: false)

        // MARK: TemplatePreferenceEntity attributes
        let templateID = NSAttributeDescription()
        templateID.name = "id"
        templateID.attributeType = .UUIDAttributeType
        templateID.isOptional = false

        let templateCreatedAt = NSAttributeDescription()
        templateCreatedAt.name = "createdAt"
        templateCreatedAt.attributeType = .dateAttributeType
        templateCreatedAt.isOptional = false

        let templateUpdatedAt = NSAttributeDescription()
        templateUpdatedAt.name = "updatedAt"
        templateUpdatedAt.attributeType = .dateAttributeType
        templateUpdatedAt.isOptional = false

        let templateSelected = NSAttributeDescription()
        templateSelected.name = "selectedTemplate"
        templateSelected.attributeType = .stringAttributeType
        templateSelected.isOptional = false

        let templateVariant = NSAttributeDescription()
        templateVariant.name = "selectedVariantID"
        templateVariant.attributeType = .stringAttributeType
        templateVariant.isOptional = true

        let templateReminderHour = NSAttributeDescription()
        templateReminderHour.name = "reminderHour"
        templateReminderHour.attributeType = .integer16AttributeType
        templateReminderHour.isOptional = true

        let templateReminderMinute = NSAttributeDescription()
        templateReminderMinute.name = "reminderMinute"
        templateReminderMinute.attributeType = .integer16AttributeType
        templateReminderMinute.isOptional = true

        let templateExtraSettings = NSAttributeDescription()
        templateExtraSettings.name = "extraSettings"
        templateExtraSettings.attributeType = .binaryDataAttributeType
        templateExtraSettings.isOptional = true
        templateExtraSettings.allowsExternalBinaryDataStorage = true

        // Assign properties
        journalEntity.properties = [
            entryBody,
            entryCreatedAt,
            entryID,
            entryIsPinned,
            entryLastEditedAt,
            entryMood,
            entryTags,
            entryTitle
        ]

        templateEntity.properties = [
            templateCreatedAt,
            templateExtraSettings,
            templateID,
            templateReminderHour,
            templateReminderMinute,
            templateSelected,
            templateVariant,
            templateUpdatedAt
        ]

        model.entities = [
            journalEntity,
            templateEntity
        ]

        return model
    }()
}
