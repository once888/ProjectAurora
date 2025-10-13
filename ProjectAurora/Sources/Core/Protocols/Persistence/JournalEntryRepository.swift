import Combine
import Foundation

protocol JournalEntryRepository {
    func entriesPublisher(for date: Date) -> AnyPublisher<[JournalEntry], Never>
    func allEntriesPublisher() -> AnyPublisher<[JournalEntry], Never>
    func addEntry(_ entry: JournalEntry) async throws
    func upsertEntry(_ entry: JournalEntry) async throws
    func deleteEntry(id: UUID) async throws
    func togglePin(for id: UUID, isPinned: Bool) async throws
}
