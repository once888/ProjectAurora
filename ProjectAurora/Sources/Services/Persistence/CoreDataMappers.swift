import CoreData

extension JournalEntry {
    init(entity: JournalEntryEntity) {
        self.init(
            id: entity.id ?? UUID(),
            title: entity.title ?? "",
            body: entity.body ?? "",
            createdAt: entity.createdAt ?? Date(),
            lastEditedAt: entity.lastEditedAt ?? entity.createdAt ?? Date(),
            mood: entity.mood.flatMap(JournalEntry.Mood.init(rawValue:)),
            tags: entity.tags?
                .split(separator: ",")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty } ?? [],
            isPinned: entity.isPinned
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

extension JournalEntryEntity {
    func update(from entry: JournalEntry) {
        id = entry.id
        title = entry.title
        body = entry.body
        createdAt = entry.createdAt
        lastEditedAt = entry.lastEditedAt
        mood = entry.mood?.rawValue
        tags = entry.tags.joined(separator: ",")
        isPinned = entry.isPinned
    }
}
