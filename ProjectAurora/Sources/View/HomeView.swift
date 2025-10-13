import SwiftUI

struct HomeView: View {

    @ObservedObject var viewModel: HomeViewModel
    @ObservedObject var journalViewModel: JournalEntriesViewModel
    let pricingConfiguration: TemplatePricingConfiguration?
    let subscriptionStatus: SubscriptionStatus
    let onUpgrade: () -> Void

    @State private var composerDraft = JournalComposerDraft()
    @State private var isComposerExpanded = false
    @FocusState private var isComposerFocused: Bool
    @State private var selectedEntry: JournalEntry?
    @State private var activeCardInfo: CardInfo?

    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    heroSection
                    quickComposer
                    if let configuration = pricingConfiguration,
                       let plan = primaryPlan(for: configuration),
                       !subscriptionStatus.isActive {
                        pricingPreviewCard(plan: plan, configuration: configuration)
                    }
                    if !journalViewModel.entries.isEmpty {
                        todayEntriesSection
                    } else {
                        emptyState
                    }
                    ForEach(viewModel.sections) { section in
                        SectionView(section: section, onCardTap: handleCardTap(_:))
                    }
                }
                .padding(.horizontal, Theme.Spacing.large)
                .padding(.vertical, Theme.Spacing.xlarge)
            }
            .background(Theme.Colors.background)
            .onAppear {
                viewModel.refresh(with: journalViewModel.entries)
            }
            .onReceive(journalViewModel.$entries) { entries in
                viewModel.refresh(with: entries)
            }
            .sheet(item: $activeCardInfo) { info in
                NavigationStack {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            Text(info.title)
                                .font(.title3.weight(.semibold))
                            switch info.content {
                            case .message(let message):
                                Text(message)
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            case .entries(let entries):
                                VStack(spacing: 16) {
                                    ForEach(entries) { entry in
                                        entryPreviewCard(entry)
                                            .onTapGesture {
                                                activeCardInfo = nil
                                                selectedEntry = entry
                                            }
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                    .navigationTitle(info.title)
                    .toolbar {
#if os(iOS) || os(tvOS)
                        ToolbarItem(placement: .cancellationAction) {
                            Button("完成") { activeCardInfo = nil }
                        }
#endif
                    }
                }
                .presentationDetents([.medium, .large])
            }
        }
        .sheet(item: $selectedEntry, content: { entry in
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
                Text("未找到日记")
                    .padding()
            }
        })
    }

    private var heroSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(viewModel.heroTitle)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.Colors.primaryText)
            Text(viewModel.heroSubtitle)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.Colors.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var quickComposer: some View {
        let shouldExpand = isComposerExpanded || !composerDraft.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if shouldExpand && !isComposerExpanded {
            DispatchQueue.main.async {
                isComposerExpanded = true
            }
        }

        return VStack(alignment: .leading, spacing: 12) {
            Text("快速记录")
                .font(.system(size: 18, weight: .semibold, design: .rounded))

            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(Color(hex: "#20C879"), lineWidth: 2)
                    )
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 6)

                VStack(alignment: .leading, spacing: 12) {
                    ZStack(alignment: .topLeading) {
                        if shouldExpand {
                            if #available(iOS 16.0, *) {
                                TextEditor(text: $composerDraft.content)
                                    .frame(minHeight: 120)
                                    .padding(.top, 8)
                                    .padding(.horizontal, 4)
                                    .scrollContentBackground(.hidden)
                                    .background(Color.clear)
                                    .focused($isComposerFocused)
                            } else {
                                TextEditor(text: $composerDraft.content)
                                    .frame(minHeight: 120)
                                    .padding(.top, 8)
                                    .padding(.horizontal, 4)
                                    .background(Color.clear)
                                    .focused($isComposerFocused)
                            }
                        } else {
                            ZStack(alignment: .leading) {
                                TextField("", text: $composerDraft.content)
                                    .textFieldStyle(.plain)
                                    .padding(.vertical, 12)
                                    .padding(.horizontal, 8)
                                    .onTapGesture {
                                        expandComposer()
                                    }
                                if composerDraft.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    Text("现在的想法是…")
                                        .foregroundColor(Color.gray.opacity(0.6))
                                        .padding(.horizontal, 8)
                                }
                            }
                        }

                        if shouldExpand && composerDraft.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            Text("现在的想法是…")
                                .foregroundColor(Color.gray.opacity(0.6))
                                .padding(.top, 14)
                                .padding(.horizontal, 10)
                        }
                    }

                    if shouldExpand {
                        HStack(spacing: 18) {
                            Text("#")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color.gray.opacity(0.6))

                            Image(systemName: "photo")
                                .foregroundColor(Color.gray.opacity(0.6))

                            Divider()
                                .frame(width: 1, height: 16)
                                .background(Color.gray.opacity(0.2))

                            Menu {
                                ForEach(JournalEntry.Mood.allCases, id: \.self) { mood in
                                    Button {
                                        composerDraft.mood = mood
                                    } label: {
                                        Label(mood.displayName, systemImage: mood.symbolName)
                                    }
                                }
                                Button("不设置情绪") { composerDraft.mood = nil }
                            } label: {
                                Image(systemName: composerDraft.mood?.symbolName ?? "face.smiling")
                                    .foregroundColor(Color.gray.opacity(0.7))
                            }

                            Menu {
                                ForEach(JournalEntriesViewModel.EntryKind.allCases) { kind in
                                    Button(kind.displayName) { composerDraft.kind = kind }
                                }
                            } label: {
                                Text(composerDraft.kind.displayName)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Color.gray.opacity(0.7))
                            }

                            Spacer()
                        }
                        .padding(.horizontal, 10)
                        .padding(.bottom, 10)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, shouldExpand ? 12 : 8)
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: shouldExpand)

                Button(action: createEntry) {
                    Image(systemName: "paperplane.fill")
                        .foregroundColor(Color.white)
                        .frame(width: 44, height: 32)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(composerDraft.isValid ? Color(hex: "#20C879") : Color.gray.opacity(0.35))
                        )
                }
                .padding(14)
                .disabled(!composerDraft.isValid)
            }
        }
    }

    private var todayEntriesSection: some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("今日记录")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.Colors.primaryText)

                LazyVStack(spacing: 12) {
                    ForEach(sortedEntries) { entry in
                        JournalEntryCard(entry: entry) {
                            selectedEntry = entry
                        } onPin: {
                            journalViewModel.togglePin(entry)
                        } onDelete: {
                            journalViewModel.deleteEntry(entry)
                        }
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("今天还没有记录")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                Text("捕捉一个灵感、复盘一次调试、写下下一步计划。")
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.Colors.secondaryText)
            }
        }
    }

    private func entryPreviewCard(_ entry: JournalEntry) -> some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    if let mood = entry.mood {
                        Image(systemName: mood.symbolName)
                            .foregroundStyle(Theme.Colors.accent)
                    }
                    Text(entry.title)
                        .font(.headline)
                }
                Text(entry.excerpt)
                    .font(.body)
                    .foregroundStyle(.secondary)
                if !entry.tags.isEmpty {
                    Text(entry.tagLine)
                        .font(.caption)
                        .foregroundStyle(Theme.Colors.secondaryText)
                }
            }
        }
    }

    private func pricingPreviewCard(plan: TemplatePricingPlan, configuration: TemplatePricingConfiguration) -> some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("解锁 Dev Diary Pro")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                Text("即时同步模板、导出 Markdown、个性化主题。")
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.Colors.secondaryText)

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(priceLine(for: plan))
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                    Text(plan.billingCycle.displayName)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.Colors.secondaryText)
                }

                Button(action: onUpgrade) {
                    Text("查看高级模板")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.Colors.accentColor)

                let others = configuration.plans.filter { $0.id != plan.id }
                if !others.isEmpty {
                    Divider().padding(.vertical, 8)
                    Text("其他方案：")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.Colors.secondaryText)
                    ForEach(others) { option in
                        Text("• \(option.billingCycle.displayName)：\(priceLine(for: option))")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.Colors.secondaryText.opacity(0.8))
                    }
                }
            }
        }
    }

    private func handleCardTap(_ card: HomeViewModel.Card) {
        switch card.action {
        case .openEntry(let id):
            if let entry = journalViewModel.entry(for: id) {
                selectedEntry = entry
            }
        case .showInfo(let title, let message):
            activeCardInfo = CardInfo(title: title, content: .message(message))
        case .showEntries(let entries):
            activeCardInfo = CardInfo(title: card.title, content: .entries(entries))
        case .none:
            break
        }
    }

    private func expandComposer() {
        guard !isComposerExpanded else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            isComposerExpanded = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            isComposerFocused = true
        }
    }

    private func createEntry() {
        guard composerDraft.isValid else { return }
        journalViewModel.addEntry(
            content: composerDraft.content,
            mood: composerDraft.mood,
            kind: composerDraft.kind
        )
        composerDraft = JournalComposerDraft()
        isComposerFocused = false
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            isComposerExpanded = false
        }
    }

    private func primaryPlan(for configuration: TemplatePricingConfiguration) -> TemplatePricingPlan? {
        configuration.defaultPlan ?? configuration.plans.first
    }

    private func priceLine(for plan: TemplatePricingPlan) -> String {
        let symbol = plan.currency.symbol
        return symbol + String(format: "%.2f", plan.amount)
    }

    private var sortedEntries: [JournalEntry] {
        journalViewModel.entries.sorted { lhs, rhs in
            if lhs.isPinned != rhs.isPinned {
                return lhs.isPinned && !rhs.isPinned
            }
            return lhs.createdAt > rhs.createdAt
        }
    }
}

private struct SectionView: View {
    let section: HomeViewModel.Section
    let onCardTap: (HomeViewModel.Card) -> Void

    var body: some View {
        ElevatedCard {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(section.title)
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.Colors.primaryText)
                    if let subtitle = section.subtitle {
                        Text(subtitle)
                            .font(.system(size: 14, weight: .regular, design: .rounded))
                            .foregroundStyle(Theme.Colors.secondaryText)
                    }
                }

                LazyVStack(spacing: 12) {
                    ForEach(section.cards) { card in
                        SectionCard(card: card)
                            .onTapGesture { onCardTap(card) }
                    }
                }
            }
        }
    }
}

private struct SectionCard: View {
    let card: HomeViewModel.Card

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: card.icon)
                .font(.system(size: 26, weight: .semibold, design: .rounded))
                .foregroundStyle(accentGradient(for: card.accent))
                .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 6) {
                Text(card.title)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.Colors.primaryText)
                Text(card.subtitle)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.Colors.secondaryText)
            }

            Spacer()

            if card.action.hasInteraction {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.Colors.secondaryText.opacity(0.6))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.03), radius: 6, x: 0, y: 4)
        )
    }

    private func accentGradient(for accent: HomeViewModel.Card.Accent) -> LinearGradient {
        switch accent {
        case .blue:
            return LinearGradient(colors: [Color(hex: "#9be7ff"), Color(hex: "#3c79ff")], startPoint: .top, endPoint: .bottomTrailing)
        case .green:
            return LinearGradient(colors: [Color(hex: "#6be585"), Color(hex: "#2ebf91")], startPoint: .top, endPoint: .bottomTrailing)
        case .orange:
            return LinearGradient(colors: [Color(hex: "#ffb347"), Color(hex: "#ff5f6d")], startPoint: .top, endPoint: .bottomTrailing)
        case .purple:
            return LinearGradient(colors: [Color(hex: "#c471ed"), Color(hex: "#8e54e9")], startPoint: .top, endPoint: .bottomTrailing)
        case .pink:
            return LinearGradient(colors: [Color(hex: "#ff9a9e"), Color(hex: "#fecfef")], startPoint: .top, endPoint: .bottomTrailing)
        }
    }
}

private struct JournalEntryCard: View {
    let entry: JournalEntry
    let onTap: () -> Void
    let onPin: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 10) {
                if let mood = entry.mood {
                    Image(systemName: mood.symbolName)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Theme.Colors.accent)
                }
                Text(entry.title)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.Colors.primaryText)
                Spacer()
                Button(action: onPin) {
                    Image(systemName: entry.isPinned ? "pin.fill" : "pin")
                        .font(.system(size: 16, weight: .bold))
                }
                .buttonStyle(.borderless)
                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .bold))
                }
                .buttonStyle(.borderless)
            }

            Text(entry.excerpt)
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundStyle(Theme.Colors.secondaryText)

            HStack {
                Text(entry.createdAt, style: .time)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.Colors.secondaryText.opacity(0.8))
                Spacer()
                if !entry.tags.isEmpty {
                    Text(entry.tagLine)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.Colors.secondaryText.opacity(0.8))
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color(hex: "#E4EBF1"), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.03), radius: 6, x: 0, y: 4)
        )
        .onTapGesture(perform: onTap)
    }
}

private struct CardInfo: Identifiable {
    enum Content {
        case message(String)
        case entries([JournalEntry])
    }

    let id = UUID()
    let title: String
    let content: Content
}

private struct JournalComposerDraft {
    var content: String = ""
    var mood: JournalEntry.Mood?
    var kind: JournalEntriesViewModel.EntryKind = .capture

    var isValid: Bool {
        !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

private struct ElevatedCard<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Theme.Colors.surface)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color(hex: "#E4EBF1"), lineWidth: 1)
            )
    }
}

extension JournalEntriesViewModel {
    func binding(for id: UUID) -> Binding<JournalEntry>? {
        guard let entry = entry(for: id) else { return nil }
        return binding(for: entry)
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        let container = PersistenceController.inMemoryContainer()
        let repository = CoreDataJournalEntryRepository(container: container)
        let viewModel = JournalEntriesViewModel(repository: repository)
        let homeViewModel = HomeViewModel()
        return NavigationStack {
            HomeView(
                viewModel: homeViewModel,
                journalViewModel: viewModel,
                pricingConfiguration: nil,
                subscriptionStatus: .notSubscribed,
                onUpgrade: {}
            )
        }
        .preferredColorScheme(.dark)
    }
}
