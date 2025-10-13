import Foundation
import Combine

@MainActor
final class ExploreViewModel: ObservableObject {

    @Published var query: String = "" {
        didSet { applyFilter() }
    }

    @Published private(set) var sections: [TaskHistorySection] = []
    @Published private(set) var resultSummary: String = ExploreViewModel.summary(completed: 0, unfinished: 0, query: nil)

    private let pomodoroRepository: PomodoroRepository
    private let calendar: Calendar
    private var allRecords: [TaskHistoryRecord] = []
    private var cancellables = Set<AnyCancellable>()

    init(pomodoroRepository: PomodoroRepository = CoreDataPomodoroRepository(), calendar: Calendar = .current) {
        self.pomodoroRepository = pomodoroRepository
        self.calendar = calendar
        self.allRecords = []
        pomodoroRepository.historyPublisher()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] records in
                guard let self = self else { return }
                self.allRecords = records
                self.applyFilter()
            }
            .store(in: &cancellables)
        applyFilter()
    }

    private func applyFilter() {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let filteredRecords: [TaskHistoryRecord]

        if trimmedQuery.isEmpty {
            filteredRecords = allRecords
        } else {
            let lowercase = trimmedQuery.lowercased()
            filteredRecords = allRecords.filter { record in
                record.title.lowercased().contains(lowercase)
            }
        }

        rebuildSections(from: filteredRecords, query: trimmedQuery.isEmpty ? nil : trimmedQuery)
    }

    private func rebuildSections(from records: [TaskHistoryRecord], query: String?) {
        let grouped = Dictionary(grouping: records) { calendar.startOfDay(for: $0.occurredAt) }
        let sortedDates = grouped.keys.sorted(by: >)
        let sections = sortedDates.map { date -> TaskHistorySection in
            let dayRecords = (grouped[date] ?? []).sorted { $0.occurredAt > $1.occurredAt }
            return TaskHistorySection(date: date, records: dayRecords)
        }

        let completedCount = records.filter { $0.status == .completed }.count
        let unfinishedCount = records.filter { $0.status == .unfinished }.count

        self.sections = sections
        self.resultSummary = ExploreViewModel.summary(
            completed: completedCount,
            unfinished: unfinishedCount,
            query: query
        )
    }

    private static func summary(completed: Int, unfinished: Int, query: String?) -> String {
        let total = completed + unfinished
        var base = "共找到 \(total) 条记录（完成 \(completed) · 未完成 \(unfinished)）"
        if let query, !query.isEmpty {
            base += "，关键字：\(query)"
        }
        return base
    }
}
