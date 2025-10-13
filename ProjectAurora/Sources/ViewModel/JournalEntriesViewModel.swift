import Combine
import Foundation
import SwiftUI

@MainActor
final class JournalEntriesViewModel: ObservableObject {
    @Published private(set) var entries: [JournalEntry] = []
    @Published private(set) var referenceDate: Date
    @Published private(set) var seededDefaults = false

    enum EntryKind: String, CaseIterable, Identifiable {
        case capture = "记录"
        case review = "复盘"

        var id: String { rawValue }
        var displayName: String { rawValue }

        fileprivate var tagValue: String {
            rawValue
        }

        fileprivate var fallbackTitle: String {
            "今日\(rawValue)"
        }
    }

    private let repository: JournalEntryRepository
    private let calendar: Calendar
    private var cancellables = Set<AnyCancellable>()
    private var currentEntriesCancellable: AnyCancellable?

    init(
        repository: JournalEntryRepository = CoreDataJournalEntryRepository(),
        referenceDate: Date = Date(),
        calendar: Calendar = .current
    ) {
        self.repository = repository
        self.referenceDate = referenceDate
        self.calendar = calendar
        subscribe(to: referenceDate)
    }

    func setReferenceDate(_ date: Date) {
        guard !calendar.isDate(date, inSameDayAs: referenceDate) else { return }
        referenceDate = date
        subscribe(to: date)
    }

    func addEntry(content: String, mood: JournalEntry.Mood?, kind: EntryKind) {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let title = makeTitle(from: trimmed, kind: kind)
        Task {
            let entry = JournalEntry(
                title: title,
                body: trimmed,
                createdAt: referenceDate,
                lastEditedAt: Date(),
                mood: mood,
                tags: [kind.tagValue]
            )
            try? await repository.addEntry(entry)
        }
    }

    func updateEntry(_ entry: JournalEntry) {
        Task {
            try? await repository.upsertEntry(entry)
        }
    }

    func deleteEntry(_ entry: JournalEntry) {
        Task {
            do {
                try await repository.deleteEntry(id: entry.id)
                await MainActor.run {
                    entries.removeAll { $0.id == entry.id }
                }
            } catch {
#if DEBUG
                print("⚠️ Failed to delete entry \(entry.id): \(error)")
#endif
            }
        }
    }

    func togglePin(_ entry: JournalEntry) {
        Task {
            do {
                try await repository.togglePin(for: entry.id, isPinned: !entry.isPinned)
            } catch {
#if DEBUG
                print("⚠️ Failed to toggle pin for \(entry.id): \(error)")
#endif
            }
        }
    }

    func entry(for id: UUID) -> JournalEntry? {
        entries.first { $0.id == id }
    }

    func binding(for entry: JournalEntry) -> Binding<JournalEntry> {
        Binding(
            get: { [weak self] in
                self?.entry(for: entry.id) ?? entry
            },
            set: { [weak self] updated in
                self?.updateEntry(updated)
            }
        )
    }
}

private extension JournalEntriesViewModel {
    func subscribe(to date: Date) {
        currentEntriesCancellable?.cancel()
        currentEntriesCancellable = repository.entriesPublisher(for: date)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] entries in
                guard let self else { return }
                if entries.isEmpty, !seededDefaults {
                    seedSamples(for: date)
                } else {
                    self.entries = entries
                }
            }
    }

    func seedSamples(for date: Date) {
        seededDefaults = true
        Task {
            for entry in JournalEntry.sampleData {
                let seeded = JournalEntry(
                    id: entry.id,
                    title: entry.title,
                    body: entry.body,
                    createdAt: date,
                    lastEditedAt: date,
                    mood: entry.mood,
                    tags: entry.tags,
                    isPinned: entry.isPinned
                )
                try? await repository.addEntry(seeded)
            }
        }
    }

    private func makeTitle(from content: String, kind: EntryKind) -> String {
        let prefix = content.prefix(18)
        let trimmedPrefix = prefix.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedPrefix.isEmpty ? kind.fallbackTitle : trimmedPrefix
    }
}
