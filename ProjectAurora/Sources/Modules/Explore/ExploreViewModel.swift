import Combine
import Foundation

@MainActor
final class ExploreViewModel: ObservableObject {

    @Published var query: String = "" {
        didSet { applyFilter() }
    }

    @Published private(set) var sections: [JournalTimelineSection] = []
    @Published private(set) var resultSummary: String = ExploreViewModel.summary(total: 0, wordCount: 0, query: nil)

    private let repository: JournalEntryRepository
    private let calendar: Calendar
    private var allEntries: [JournalEntry] = []
    private var cancellables = Set<AnyCancellable>()

    init(
        repository: JournalEntryRepository = CoreDataJournalEntryRepository(),
        calendar: Calendar = .current
    ) {
        self.repository = repository
        self.calendar = calendar
        repository.allEntriesPublisher()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] entries in
                guard let self else { return }
                self.allEntries = entries
                self.applyFilter()
            }
            .store(in: &cancellables)
    }

    private func applyFilter() {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let filteredEntries: [JournalEntry]

        if trimmedQuery.isEmpty {
            filteredEntries = allEntries
        } else {
            let lowercase = trimmedQuery.lowercased()
            filteredEntries = allEntries.filter { entry in
                entry.title.lowercased().contains(lowercase)
                    || entry.body.lowercased().contains(lowercase)
                    || entry.tags.joined(separator: " ").lowercased().contains(lowercase)
                    || entry.mood?.displayName.lowercased().contains(lowercase) == true
            }
        }

        rebuildSections(from: filteredEntries, query: trimmedQuery.isEmpty ? nil : trimmedQuery)
    }

    private func rebuildSections(from entries: [JournalEntry], query: String?) {
        let grouped = Dictionary(grouping: entries) { calendar.startOfDay(for: $0.createdAt) }
        let sortedDates = grouped.keys.sorted(by: >)
        let sections = sortedDates.map { date -> JournalTimelineSection in
            let dayEntries = (grouped[date] ?? []).sorted { lhs, rhs in
                if lhs.isPinned != rhs.isPinned {
                    return lhs.isPinned && !rhs.isPinned
                }
                return lhs.createdAt > rhs.createdAt
            }
            return JournalTimelineSection(date: date, entries: dayEntries)
        }

        let totalWordCount = entries.reduce(0) { $0 + $1.wordCount }

        self.sections = sections
        self.resultSummary = ExploreViewModel.summary(
            total: entries.count,
            wordCount: totalWordCount,
            query: query
        )
    }

    private static func summary(total: Int, wordCount: Int, query: String?) -> String {
        var base = "共找到 \(total) 条日记 · \(wordCount) 字"
        if let query, !query.isEmpty {
            base += " · 关键词：\(query)"
        }
        return base
    }
}
