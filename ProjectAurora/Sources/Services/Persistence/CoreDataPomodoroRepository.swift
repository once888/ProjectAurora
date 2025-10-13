import Combine
import CoreData

final class CoreDataPomodoroRepository: PomodoroRepository {
    private let container: NSPersistentContainer
    private var subject: CurrentValueSubject<[TaskHistoryRecord], Never>
    private var notificationToken: NSObjectProtocol?

    init(container: NSPersistentContainer = PersistenceController.shared) {
        self.container = container
        self.subject = CurrentValueSubject(Self.fetchAll(in: container.viewContext))

        notificationToken = NotificationCenter.default.addObserver(
            forName: .NSManagedObjectContextObjectsDidChange,
            object: container.viewContext,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            subject.send(Self.fetchAll(in: container.viewContext))
        }
    }

    deinit {
        if let token = notificationToken {
            NotificationCenter.default.removeObserver(token)
        }
    }

    func historyPublisher() -> AnyPublisher<[TaskHistoryRecord], Never> {
        subject.eraseToAnyPublisher()
    }

    func recordSession(_ record: TaskHistoryRecord) async throws {
        try await container.performBackgroundTask { context in
            let session = PomodoroSessionEntity(context: context)
            session.update(from: record, context: context)
            try context.save()
        }
    }

    private static func fetchAll(in context: NSManagedObjectContext) -> [TaskHistoryRecord] {
        let request: NSFetchRequest<PomodoroSessionEntity> = PomodoroSessionEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "occurredAt", ascending: false)]
        do {
            return try context.fetch(request).map { TaskHistoryRecord(session: $0) }
        } catch {
            #if DEBUG
            print("⚠️ CoreDataPomodoroRepository.fetchAll 出错：\(error)")
            #endif
            return []
        }
    }
}
