import Combine
import Foundation

protocol TaskRepository {
    func tasksPublisher(for date: Date) -> AnyPublisher<[AuroraTask], Never>
    func addTask(title: String, focusMinutes: Int, targetPomodoros: Int, date: Date) async throws
    func update(task: AuroraTask) async throws
    func delete(taskID: UUID) async throws
    func recordPomodoro(taskID: UUID, minutes: Int, markCompleted: Bool) async throws
    func reopen(taskID: UUID) async throws
}
