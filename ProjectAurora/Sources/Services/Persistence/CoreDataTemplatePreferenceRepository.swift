import Combine
import CoreData

final class CoreDataTemplatePreferenceRepository: TemplatePreferenceRepository {
    private let container: NSPersistentContainer
    private let subject: CurrentValueSubject<UserTemplatePreference?, Never>

    init(container: NSPersistentContainer = PersistenceController.shared) {
        self.container = container
        subject = CurrentValueSubject(Self.fetchCurrent(in: container.viewContext))
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(handleContextChange(_:)),
                                               name: .NSManagedObjectContextObjectsDidChange,
                                               object: container.viewContext)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func preferencePublisher() -> AnyPublisher<UserTemplatePreference?, Never> {
        subject.eraseToAnyPublisher()
    }

    func save(_ preference: UserTemplatePreference) async throws {
        try await container.performBackgroundTask { context in
            let entity = try Self.fetchOrCreate(in: context)
            entity.update(from: preference)
            try context.save()
        }
    }

    func clear() async throws {
        try await container.performBackgroundTask { context in
            let request: NSFetchRequest<TemplatePreferenceEntity> = TemplatePreferenceEntity.fetchRequest()
            let results = try context.fetch(request)
            results.forEach { context.delete($0) }
            try context.save()
        }
    }

    func currentPreference() -> UserTemplatePreference? {
        subject.value
    }

    @objc private func handleContextChange(_ notification: Notification) {
        subject.send(Self.fetchCurrent(in: container.viewContext))
    }

    private static func fetchCurrent(in context: NSManagedObjectContext) -> UserTemplatePreference? {
        let request: NSFetchRequest<TemplatePreferenceEntity> = TemplatePreferenceEntity.fetchRequest()
        request.fetchLimit = 1
        guard let entity = try? context.fetch(request).first else { return nil }
        return UserTemplatePreference(entity: entity)
    }

    private static func fetchOrCreate(in context: NSManagedObjectContext) throws -> TemplatePreferenceEntity {
        let request: NSFetchRequest<TemplatePreferenceEntity> = TemplatePreferenceEntity.fetchRequest()
        request.fetchLimit = 1
        if let existing = try context.fetch(request).first {
            return existing
        }
        let entity = TemplatePreferenceEntity(context: context)
        entity.id = UUID()
        return entity
    }
}
