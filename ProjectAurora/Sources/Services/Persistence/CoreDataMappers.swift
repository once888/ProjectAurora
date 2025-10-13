import CoreData

extension AuroraTask {
    init(entity: TaskEntity) {
        self.init(
            id: entity.id ?? UUID(),
            title: entity.title ?? "",
            isCompleted: entity.isCompleted,
            completedAt: entity.completedAt,
            focusDurationMinutes: Int(entity.focusDuration),
            completedPomodoros: Int(entity.completedPomodoros),
            targetPomodoros: Int(entity.targetPomodoros)
        )
    }
}

extension TaskHistoryRecord {
    init(session: PomodoroSessionEntity) {
        self.init(
            id: session.id ?? UUID(),
            taskID: session.task?.id ?? UUID(),
            title: session.task?.title ?? "",
            occurredAt: session.occurredAt ?? Date(),
            durationMinutes: Int(session.durationMinutes),
            pomodoroCount: Int(session.task?.completedPomodoros ?? 0),
            status: session.wasCompleted ? .completed : .unfinished
        )
    }
}

extension UserTemplatePreference {
    init?(entity: TemplatePreferenceEntity) {
        guard let templateRaw = entity.selectedTemplate,
              let template = TemplateType(rawValue: templateRaw),
              let createdAt = entity.createdAt,
              let updatedAt = entity.updatedAt else { return nil }

        var extra: [String: AnyCodable] = [:]
        if let data = entity.extraSettings,
           let decoded = try? JSONDecoder().decode([String: AnyCodable].self, from: data) {
            extra = decoded
        }

        var reminder: DateComponents?
        if entity.reminderHour != Int16.min {
            reminder = DateComponents(hour: Int(entity.reminderHour), minute: Int(entity.reminderMinute))
        }

        self.init(
            selectedTemplate: template,
            selectedVariantID: entity.selectedVariantID,
            reminderTimeComponents: reminder,
            extraSettings: extra,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

extension TemplatePreferenceEntity {
    func update(from preference: UserTemplatePreference) {
        id = id ?? UUID()
        selectedTemplate = preference.selectedTemplate.rawValue
        selectedVariantID = preference.selectedVariantID
        createdAt = preference.createdAt
        updatedAt = preference.updatedAt
        if let reminder = preference.reminderTimeComponents {
            reminderHour = Int16(reminder.hour ?? 0)
            reminderMinute = Int16(reminder.minute ?? 0)
        } else {
            reminderHour = Int16.min
            reminderMinute = Int16.min
        }
        if let data = try? JSONEncoder().encode(preference.extraSettings) {
            extraSettings = data
        }
    }
}

extension TaskEntity {
    func update(from task: AuroraTask) {
        id = task.id
        title = task.title
        isCompleted = task.isCompleted
        completedAt = task.completedAt
        focusDuration = Int16(task.focusDurationMinutes)
        completedPomodoros = Int16(task.completedPomodoros)
        targetPomodoros = Int16(task.targetPomodoros)
        if createdAt == nil {
            createdAt = Date()
        }
    }
}

extension PomodoroSessionEntity {
    func update(from record: TaskHistoryRecord, context: NSManagedObjectContext) {
        id = record.id
        occurredAt = record.occurredAt
        durationMinutes = Int16(record.durationMinutes)
        wasCompleted = record.status == .completed
        if task == nil {
            let fetch: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
            fetch.predicate = NSPredicate(format: "id == %@", record.taskID as CVarArg)
            task = (try? context.fetch(fetch))?.first
        }
    }
}
