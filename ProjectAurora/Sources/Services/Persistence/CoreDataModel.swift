import CoreData

enum CoreDataModel {
    static let shared: NSManagedObjectModel = {
        let model = NSManagedObjectModel()

        let taskEntity = NSEntityDescription()
        taskEntity.name = "TaskEntity"
        taskEntity.managedObjectClassName = NSStringFromClass(TaskEntity.self)

        let sessionEntity = NSEntityDescription()
        sessionEntity.name = "PomodoroSessionEntity"
        sessionEntity.managedObjectClassName = NSStringFromClass(PomodoroSessionEntity.self)

        let templateEntity = NSEntityDescription()
        templateEntity.name = "TemplatePreferenceEntity"
        templateEntity.managedObjectClassName = NSStringFromClass(TemplatePreferenceEntity.self)

        // MARK: TaskEntity attributes
        let taskID = NSAttributeDescription()
        taskID.name = "id"
        taskID.attributeType = .UUIDAttributeType
        taskID.isOptional = false

        let taskTitle = NSAttributeDescription()
        taskTitle.name = "title"
        taskTitle.attributeType = .stringAttributeType
        taskTitle.isOptional = false

        let taskCreatedAt = NSAttributeDescription()
        taskCreatedAt.name = "createdAt"
        taskCreatedAt.attributeType = .dateAttributeType
        taskCreatedAt.isOptional = false

        let taskCompletedAt = NSAttributeDescription()
        taskCompletedAt.name = "completedAt"
        taskCompletedAt.attributeType = .dateAttributeType
        taskCompletedAt.isOptional = true

        let taskFocusDuration = NSAttributeDescription()
        taskFocusDuration.name = "focusDuration"
        taskFocusDuration.attributeType = .integer16AttributeType
        taskFocusDuration.isOptional = true
        taskFocusDuration.defaultValue = NSNumber(value: 25)

        let taskCompletedPomodoros = NSAttributeDescription()
        taskCompletedPomodoros.name = "completedPomodoros"
        taskCompletedPomodoros.attributeType = .integer16AttributeType
        taskCompletedPomodoros.isOptional = true
        taskCompletedPomodoros.defaultValue = NSNumber(value: 0)

        let taskTargetPomodoros = NSAttributeDescription()
        taskTargetPomodoros.name = "targetPomodoros"
        taskTargetPomodoros.attributeType = .integer16AttributeType
        taskTargetPomodoros.isOptional = true
        taskTargetPomodoros.defaultValue = NSNumber(value: 1)

        let taskIsCompleted = NSAttributeDescription()
        taskIsCompleted.name = "isCompleted"
        taskIsCompleted.attributeType = .booleanAttributeType
        taskIsCompleted.isOptional = false
        taskIsCompleted.defaultValue = NSNumber(value: false)

        let taskOrderIndex = NSAttributeDescription()
        taskOrderIndex.name = "orderIndex"
        taskOrderIndex.attributeType = .integer16AttributeType
        taskOrderIndex.isOptional = true
        taskOrderIndex.defaultValue = NSNumber(value: 0)

        // MARK: PomodoroSessionEntity attributes
        let sessionID = NSAttributeDescription()
        sessionID.name = "id"
        sessionID.attributeType = .UUIDAttributeType
        sessionID.isOptional = false

        let sessionOccurredAt = NSAttributeDescription()
        sessionOccurredAt.name = "occurredAt"
        sessionOccurredAt.attributeType = .dateAttributeType
        sessionOccurredAt.isOptional = false

        let sessionDuration = NSAttributeDescription()
        sessionDuration.name = "durationMinutes"
        sessionDuration.attributeType = .integer16AttributeType
        sessionDuration.isOptional = true
        sessionDuration.defaultValue = NSNumber(value: 0)

        let sessionWasCompleted = NSAttributeDescription()
        sessionWasCompleted.name = "wasCompleted"
        sessionWasCompleted.attributeType = .booleanAttributeType
        sessionWasCompleted.isOptional = false
        sessionWasCompleted.defaultValue = NSNumber(value: true)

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

        // MARK: Relationships
        let taskSessions = NSRelationshipDescription()
        taskSessions.name = "sessions"
        taskSessions.destinationEntity = sessionEntity
        taskSessions.minCount = 0
        taskSessions.maxCount = 0
        taskSessions.deleteRule = .cascadeDeleteRule
        taskSessions.isOptional = true

        let sessionTask = NSRelationshipDescription()
        sessionTask.name = "task"
        sessionTask.destinationEntity = taskEntity
        sessionTask.minCount = 1
        sessionTask.maxCount = 1
        sessionTask.deleteRule = .cascadeDeleteRule
        sessionTask.isOptional = false

        taskSessions.inverseRelationship = sessionTask
        sessionTask.inverseRelationship = taskSessions

        // Assign properties
        taskEntity.properties = [
            taskCompletedAt,
            taskCompletedPomodoros,
            taskCreatedAt,
            taskFocusDuration,
            taskID,
            taskIsCompleted,
            taskOrderIndex,
            taskTargetPomodoros,
            taskTitle,
            taskSessions
        ]

        sessionEntity.properties = [
            sessionDuration,
            sessionID,
            sessionOccurredAt,
            sessionWasCompleted,
            sessionTask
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
            taskEntity,
            sessionEntity,
            templateEntity
        ]

        return model
    }()
}
