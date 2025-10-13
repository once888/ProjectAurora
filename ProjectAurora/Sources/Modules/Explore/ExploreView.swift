import SwiftUI

@MainActor
struct ExploreView: View {

    @StateObject private var viewModel: ExploreViewModel
    @ObservedObject private var journalViewModel: JournalEntriesViewModel
    @State private var selectedEntry: JournalEntry?

    init(viewModel: ExploreViewModel, journalViewModel: JournalEntriesViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _journalViewModel = ObservedObject(wrappedValue: journalViewModel)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: Theme.Spacing.large) {
                if !viewModel.sections.isEmpty {
                    summarySection
                }

                if viewModel.sections.isEmpty {
                    emptyState
                } else {
                    ForEach(viewModel.sections) { section in
                        timelineSection(section)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.large)
            .padding(.vertical, Theme.Spacing.xlarge)
        }
        .background(Theme.Colors.background)
        .navigationTitle("发现")
        .searchable(text: $viewModel.query, prompt: "搜索标题、正文或标签")
        .sheet(item: $selectedEntry) { entry in
            if let binding = journalViewModel.binding(for: entry.id) {
                NavigationStack {
                    JournalEntryEditorView(
                        entry: binding,
                        onDelete: {
                            let snapshot = binding.wrappedValue
                            journalViewModel.deleteEntry(snapshot)
                            selectedEntry = nil
                        },
                        onClose: { selectedEntry = nil }
                    )
                }
                .presentationDetents([.large])
            } else {
                Text("未找到日记").padding()
            }
        }
    }

    private var summarySection: some View {
        ExploreCard {
            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel.resultSummary)
                    .font(.footnote)
                    .foregroundColor(Theme.Colors.secondaryText)
                if let firstSection = viewModel.sections.first {
                    Text("最近更新：\(firstSection.formattedDateLine)")
                        .font(.caption)
                        .foregroundStyle(Theme.Colors.secondaryText.opacity(0.7))
                }
            }
        }
    }

    private func timelineSection(_ section: JournalTimelineSection) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(section.headerTitle)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(Theme.Colors.primaryText)
            if !section.tagCloud.isEmpty {
                Text(section.tagCloud.map { "#\($0)" }.joined(separator: " "))
                    .font(.caption)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
            LazyVStack(spacing: 12) {
                ForEach(section.entries) { entry in
                    entryRow(entry)
                }
            }
        }
    }

    private func entryRow(_ entry: JournalEntry) -> some View {
        ExploreCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    if entry.isPinned {
                        Image(systemName: "pin.fill")
                            .foregroundStyle(Theme.Colors.accent)
                    }
                    Text(entry.title)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(Theme.Colors.primaryText)
                    Spacer()
                    Text(entry.createdAt, style: .time)
                        .font(.caption)
                        .foregroundColor(Theme.Colors.secondaryText)
                }

                Text(entry.excerpt)
                    .font(.body)
                    .foregroundColor(Theme.Colors.secondaryText)
                    .lineLimit(3)

                HStack(spacing: 14) {
                    if let mood = entry.mood {
                        Label(mood.displayName, systemImage: mood.symbolName)
                            .labelStyle(.titleAndIcon)
                            .foregroundColor(Theme.Colors.secondaryText)
                    }
                    if !entry.tags.isEmpty {
                        Text(entry.tagLine)
                            .font(.caption)
                            .foregroundColor(Theme.Colors.secondaryText.opacity(0.85))
                    }
                    Spacer()
                    Button {
                        journalViewModel.togglePin(entry)
                    } label: {
                        Label(entry.isPinned ? "取消置顶" : "置顶", systemImage: entry.isPinned ? "pin.slash" : "pin")
                            .labelStyle(.iconOnly)
                    }
                    .buttonStyle(.plain)

                    Button(role: .destructive) {
                        journalViewModel.deleteEntry(entry)
                    } label: {
                        Image(systemName: "trash")
                    }
                    .buttonStyle(.plain)
                }
                .font(.footnote.weight(.semibold))
                .foregroundColor(Theme.Colors.secondaryText.opacity(0.8))
            }
        }
        .onTapGesture {
            selectedEntry = entry
        }
    }

    private var emptyState: some View {
        ExploreCard {
            VStack(spacing: 12) {
                Image(systemName: "book.closed")
                    .font(.system(size: 42))
                    .foregroundStyle(Theme.Colors.secondaryText)
                Text("暂无历史记录")
                    .font(.headline)
                    .foregroundStyle(Theme.Colors.primaryText)
                Text("开始在首页写下第一条日记，过去的记录会自动归档在这里。")
                    .font(.footnote)
                    .foregroundStyle(Theme.Colors.secondaryText)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

struct ExploreView_Previews: PreviewProvider {
    static var previews: some View {
        let container = PersistenceController.inMemoryContainer()
        let repository = CoreDataJournalEntryRepository(container: container)
        let journalViewModel = JournalEntriesViewModel(repository: repository)
        let viewModel = ExploreViewModel(repository: repository)
        return NavigationStack {
            ExploreView(viewModel: viewModel, journalViewModel: journalViewModel)
        }
        .preferredColorScheme(.dark)
    }
}

private struct ExploreCard<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 5)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color(hex: "#E4EBF1"), lineWidth: 1)
            )
    }
}
