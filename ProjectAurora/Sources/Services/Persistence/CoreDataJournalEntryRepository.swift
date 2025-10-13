import Combine
import CoreData

final class CoreDataJournalEntryRepository: JournalEntryRepository {
    private let container: NSPersistentContainer
    private let calendar: Calendar
    private var subjects: [String: CurrentValueSubject<[JournalEntry], Never>] = [:]
    private let allEntriesSubject: CurrentValueSubject<[JournalEntry], Never>
    private var notificationToken: NSObjectProtocol?

    init(
        container: NSPersistentContainer = PersistenceController.shared,
        calendar: Calendar = .current
    ) {
        self.container = container
        self.calendar = calendar
        self.allEntriesSubject = CurrentValueSubject(
            Self.fetchAllEntries(in: container.viewContext)
        )

        notificationToken = NotificationCenter.default.addObserver(
            forName: .NSManagedObjectContextObjectsDidChange,
            object: container.viewContext,
            queue: .main
        ) { [weak self] _ in
            self?.refreshAll()
        }
    }

    deinit {
        if let token = notificationToken {
            NotificationCenter.default.removeObserver(token)
        }
    }

    func entriesPublisher(for date: Date) -> AnyPublisher<[JournalEntry], Never> {
        let key = cacheKey(for: date)
        if let cached = subjects[key] {
            return cached.eraseToAnyPublisher()
        }
        let subject = CurrentValueSubject<[JournalEntry], Never>(fetchEntries(for: date))
        subjects[key] = subject
        return subject.eraseToAnyPublisher()
    }

    func allEntriesPublisher() -> AnyPublisher<[JournalEntry], Never> {
        allEntriesSubject.eraseToAnyPublisher()
    }

    func addEntry(_ entry: JournalEntry) async throws {
        try await upsertEntry(entry)
    }

    func upsertEntry(_ entry: JournalEntry) async throws {
        try await container.performBackgroundTask { context in
            let entity = try self.fetchEntry(entry.id, in: context) ?? JournalEntryEntity(context: context)
            entity.update(from: entry)
            if entity.createdAt == nil {
                entity.createdAt = entry.createdAt
            }
            if entity.lastEditedAt == nil {
                entity.lastEditedAt = entry.lastEditedAt
            }
            try context.save()
        }
    }

    func deleteEntry(id: UUID) async throws {
        try await container.performBackgroundTask { context in
            guard let entity = try self.fetchEntry(id, in: context) else { return }
            context.delete(entity)
            try context.save()
        }
    }

    func togglePin(for id: UUID, isPinned: Bool) async throws {
        try await container.performBackgroundTask { context in
            guard let entity = try self.fetchEntry(id, in: context) else { return }
            entity.isPinned = isPinned
            entity.lastEditedAt = Date()
            try context.save()
        }
    }
}

private extension CoreDataJournalEntryRepository {
    func cacheKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: calendar.startOfDay(for: date))
    }

    func refreshAll() {
        subjects.forEach { key, subject in
            guard let date = dateFromKey(key) else { return }
            subject.send(fetchEntries(for: date))
        }
        allEntriesSubject.send(Self.fetchAllEntries(in: container.viewContext))
    }

    func dateFromKey(_ key: String) -> Date? {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: key)
    }

    func fetchEntries(for date: Date) -> [JournalEntry] {
        let request: NSFetchRequest<JournalEntryEntity> = JournalEntryEntity.fetchRequest()
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
        request.predicate = NSPredicate(
            format: "createdAt >= %@ AND createdAt < %@",
            start as NSDate, end as NSDate
        )
        request.sortDescriptors = [
            NSSortDescriptor(key: "isPinned", ascending: false),
            NSSortDescriptor(key: "createdAt", ascending: false)
        ]
        do {
            return try container.viewContext
                .fetch(request)
                .map(JournalEntry.init(entity:))
        } catch {
#if DEBUG
            print("⚠️ CoreDataJournalEntryRepository.fetchEntries error: \(error)")
#endif
            return []
        }
    }

    func fetchEntry(_ id: UUID, in context: NSManagedObjectContext) throws -> JournalEntryEntity? {
        let request: NSFetchRequest<JournalEntryEntity> = JournalEntryEntity.fetchRequest()
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        return try context.fetch(request).first
    }

    static func fetchAllEntries(in context: NSManagedObjectContext) -> [JournalEntry] {
        let request: NSFetchRequest<JournalEntryEntity> = JournalEntryEntity.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(key: "createdAt", ascending: false)
        ]
        do {
            return try context.fetch(request).map(JournalEntry.init(entity:))
        } catch {
#if DEBUG
            print("⚠️ CoreDataJournalEntryRepository.fetchAllEntries error: \(error)")
#endif
            return []
        }
    }
}
