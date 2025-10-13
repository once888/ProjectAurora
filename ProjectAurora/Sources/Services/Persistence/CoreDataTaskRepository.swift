import Combine
import CoreData

final class CoreDataTaskRepository: TaskRepository {
    private let container: NSPersistentContainer
    private let calendar: Calendar
    private var subjects: [String: CurrentValueSubject<[AuroraTask], Never>] = [:]
    private var notificationToken: NSObjectProtocol?

    init(container: NSPersistentContainer = PersistenceController.shared, calendar: Calendar = .current) {
        self.container = container
        self.calendar = calendar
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

    func tasksPublisher(for date: Date) -> AnyPublisher<[AuroraTask], Never> {
        let key = cacheKey(for: date)
        if let existing = subjects[key] {
            return existing.eraseToAnyPublisher()
        }
        let subject = CurrentValueSubject<[AuroraTask], Never>(fetchTasks(for: date))
        subjects[key] = subject
        return subject.eraseToAnyPublisher()
    }

    func addTask(title: String, focusMinutes: Int, targetPomodoros: Int, date: Date) async throws {
        try await container.performBackgroundTask { context in
            let entity = TaskEntity(context: context)
            entity.id = UUID()
            entity.title = title
            entity.createdAt = date
            entity.focusDuration = Int16(focusMinutes)
            entity.completedPomodoros = 0
            entity.targetPomodoros = Int16(max(1, targetPomodoros))
            entity.isCompleted = false
            try context.save()
        }
    }

    func update(task: AuroraTask) async throws {
        try await container.performBackgroundTask { context in
            guard let entity = try self.fetchTask(task.id, in: context) else { return }
            entity.update(from: task)
            try context.save()
        }
    }

    func delete(taskID: UUID) async throws {
        try await container.performBackgroundTask { context in
            guard let entity = try self.fetchTask(taskID, in: context) else { return }
            context.delete(entity)
            try context.save()
        }
    }

    func recordPomodoro(taskID: UUID, minutes: Int, markCompleted: Bool) async throws {
        try await container.performBackgroundTask { context in
            guard let entity = try self.fetchTask(taskID, in: context) else { return }
            entity.focusDuration = Int16(minutes)
            entity.completedPomodoros += 1

            let shouldComplete = markCompleted || (entity.targetPomodoros > 0 && entity.completedPomodoros >= entity.targetPomodoros)
            if shouldComplete {
                entity.isCompleted = true
                entity.completedAt = Date()
            }

            try context.save()
        }
    }

    func reopen(taskID: UUID) async throws {
        try await container.performBackgroundTask { context in
            guard let entity = try self.fetchTask(taskID, in: context) else { return }
            entity.isCompleted = false
            entity.completedAt = nil
            try context.save()
        }
    }
}

private extension CoreDataTaskRepository {
    func cacheKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: calendar.startOfDay(for: date))
    }

    func refreshAll() {
        for key in subjects.keys {
            guard let date = dateFromKey(key) else { continue }
            subjects[key]?.send(fetchTasks(for: date))
        }
    }

    func dateFromKey(_ key: String) -> Date? {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: key)
    }

    func fetchTasks(for date: Date) -> [AuroraTask] {
        let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
        request.predicate = NSPredicate(format: "createdAt >= %@ AND createdAt < %@", start as NSDate, end as NSDate)
        request.sortDescriptors = [
            NSSortDescriptor(key: "orderIndex", ascending: true),
            NSSortDescriptor(key: "createdAt", ascending: true)
        ]
        do {
            return try container.viewContext.fetch(request).map { AuroraTask(entity: $0) }
        } catch {
            #if DEBUG
            print("⚠️ CoreDataTaskRepository.fetchTasks 出错：\(error)")
            #endif
            return []
        }
    }

    func fetchTask(_ id: UUID, in context: NSManagedObjectContext) throws -> TaskEntity? {
        let request: NSFetchRequest<TaskEntity> = TaskEntity.fetchRequest()
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        return try context.fetch(request).first
    }
}
