import Combine

protocol PomodoroRepository {
    func historyPublisher() -> AnyPublisher<[TaskHistoryRecord], Never>
    func recordSession(_ record: TaskHistoryRecord) async throws
}
