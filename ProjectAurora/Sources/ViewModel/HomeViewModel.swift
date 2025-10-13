import Foundation

/// 模板驱动的首页信息流 ViewModel，面向开发者专用日记。
@MainActor
final class HomeViewModel: ObservableObject {

    struct Section: Identifiable {
        let id = UUID()
        let title: String
        let subtitle: String?
        let cards: [Card]
    }

    struct Card: Identifiable {
        enum Accent: String {
            case blue
            case green
            case orange
            case purple
            case pink

            var systemImageName: String {
                switch self {
                case .blue: return "circle.fill"
                case .green: return "leaf.fill"
                case .orange: return "sun.max.fill"
                case .purple: return "moon.stars.fill"
                case .pink: return "heart.fill"
                }
            }
        }

        let id = UUID()
        let title: String
        let subtitle: String
        let icon: String
        let accent: Accent
        let action: Action

        enum Action {
            case openEntry(UUID)
            case showInfo(title: String, message: String)
            case showEntries([JournalEntry])
            case none

            var hasInteraction: Bool {
                switch self {
                case .none:
                    return false
                default:
                    return true
                }
            }
        }
    }

    @Published private(set) var heroTitle: String = "欢迎来到 Dev Diary"
    @Published private(set) var heroSubtitle: String = "写点什么，记录今天的发现与卡点"
    @Published private(set) var sections: [Section] = []
    @Published private(set) var activeTheme: BrandThemeProfile = BrandThemeProvider.defaultTheme(for: .journal)

    private let calendar = Calendar.current

    func applyTemplateContext(templatePack: TemplatePack?, preference: UserTemplatePreference?) {
        guard let templatePack else {
            activeTheme = BrandThemeProvider.defaultTheme(for: .journal)
            return
        }
        activeTheme = resolveTheme(for: templatePack.type, preference: preference)
    }

    func refresh(with entries: [JournalEntry]) {
        let today = entries.filter { calendar.isDateInToday($0.createdAt) }
        let wordCount = today.reduce(0) { $0 + $1.wordCount }
        if today.isEmpty {
            heroTitle = "写下今天的第一条记录"
            heroSubtitle = "用一句话描述当前的心态或进展，保持日常复盘的节奏。"
        } else {
            heroTitle = "今日已记录 \(today.count) 条"
            heroSubtitle = "累计 \(wordCount) 字，继续用片段捕捉进度与灵感。"
        }

        sections = buildSections(for: entries)
    }

    private func resolveTheme(for template: TemplateType, preference: UserTemplatePreference?) -> BrandThemeProfile {
        let recommended = BrandThemeProvider.recommendedThemes(for: template)
        guard let preference = preference,
              let themeID = preference.extraSettings["brandTheme"]?.stringValue,
              let theme = recommended.first(where: { $0.id == themeID })
        else {
            return BrandThemeProvider.defaultTheme(for: template)
        }
        return theme
    }
}

private extension HomeViewModel {
    func buildSections(for entries: [JournalEntry]) -> [Section] {
        var builder: [Section] = []

        if let highlights = buildHighlightsSection(for: entries) {
            builder.append(highlights)
        }

        builder.append(buildInsightsSection(for: entries))
        builder.append(buildPracticeSection())

        return builder
    }

    func buildHighlightsSection(for entries: [JournalEntry]) -> Section? {
        let pinned = entries.filter { $0.isPinned }
        let latest = entries.sorted(by: { $0.createdAt > $1.createdAt }).prefix(3)

        guard !pinned.isEmpty || !latest.isEmpty else { return nil }

        var cards: [Card] = []

        if let firstPinned = pinned.first {
            cards.append(
                Card(
                    title: "置顶：\(firstPinned.title)",
                    subtitle: firstPinned.excerpt.isEmpty ? "点击查看完整内容" : firstPinned.excerpt,
                    icon: firstPinned.mood?.symbolName ?? "pin.fill",
                    accent: .orange,
                    action: .openEntry(firstPinned.id)
                )
            )
        }

        if !latest.isEmpty {
            let latestList = Array(latest)
            let subtitle: String
            if latestList.count == 1 {
                subtitle = latestList[0].excerpt
            } else {
                let titles = latestList.map(\.title).joined(separator: " · ")
                subtitle = "最新的记录：\(titles)"
            }
            cards.append(
                Card(
                    title: "最近 3 条记录",
                    subtitle: subtitle,
                    icon: "clock.arrow.circlepath",
                    accent: .blue,
                    action: .showEntries(latestList)
                )
            )
        }

        if let moodCard = buildMoodHighlight(for: entries) {
            cards.append(moodCard)
        }

        return Section(
            title: "今日亮点",
            subtitle: "从置顶与最新的记录开始回顾",
            cards: cards
        )
    }

    func buildMoodHighlight(for entries: [JournalEntry]) -> Card? {
        let moods = entries.compactMap(\.mood)
        guard !moods.isEmpty else { return nil }
        let grouped = Dictionary(grouping: moods, by: { $0 })
        let sorted = grouped.sorted { $0.value.count > $1.value.count }
        guard let dominant = sorted.first else { return nil }
        let mood = dominant.key
        let percentage = Int(Double(dominant.value.count) / Double(moods.count) * 100)

        return Card(
            title: "主导情绪：\(mood.displayName)",
            subtitle: "占比 \(percentage)% · 点击查看情绪记录建议",
            icon: mood.symbolName,
            accent: .pink,
            action: .showInfo(
                title: "情绪反思",
                message: "你最近记录的开发心情多为「\(mood.displayName)」。建议在每条日记里额外描述触发该情绪的事件，以及下一步的应对策略。"
            )
        )
    }

    func buildInsightsSection(for entries: [JournalEntry]) -> Section {
        let wordCount = entries.reduce(0) { $0 + $1.wordCount }
        let uniqueTags = Array(Set(entries.flatMap(\.tags))).sorted()
        let tagSubtitle = uniqueTags.isEmpty ? "给日记打上标签，未来查找会更快。" : uniqueTags.map { "#\($0)" }.joined(separator: " ")

        let cadenceMessage: String
        if entries.isEmpty {
            cadenceMessage = "还没有记录，固定一个触发节点（如每日 standup 后）即可从零开始。"
        } else {
            let firstDate = entries.min(by: { $0.createdAt < $1.createdAt })?.createdAt ?? Date()
            let days = max(1, calendar.dateComponents([.day], from: firstDate, to: Date()).day ?? 1)
            let average = Double(entries.count) / Double(days)
            cadenceMessage = "平均每天 \(String(format: "%.1f", average)) 条记录，保持轻量也能形成可追溯的知识库。"
        }

        let cards: [Card] = [
            Card(
                title: "累计字数",
                subtitle: "\(wordCount) 字",
                icon: "character.book.closed.fill",
                accent: .purple,
                action: .none
            ),
            Card(
                title: "标签云",
                subtitle: tagSubtitle,
                icon: "number",
                accent: .green,
                action: .none
            ),
            Card(
                title: "记录节奏",
                subtitle: cadenceMessage,
                icon: "metronome",
                accent: .orange,
                action: .none
            )
        ]

        return Section(
            title: "洞察概览",
            subtitle: "量化你的开发日志，快速掌握走势",
            cards: cards
        )
    }

    func buildPracticeSection() -> Section {
        let tips: [(title: String, subtitle: String, detail: String, accent: Card.Accent, icon: String)] = [
            (
                "结构化记录",
                "用「问题 / 洞察 / 下一步」三段法，保持条理。",
                "先写清楚遇到的问题或进展，再补充分析洞察，最后列出下一步的行动。这种结构利于跨天回顾。"
            , .blue, "square.and.pencil"),
            (
                "沉淀代码片段",
                "把核心片段和命令行加入正文或附注。",
                "当你下次搜索时，可以直接复制复用，减少重复排查的时间。"
            , .green, "chevron.left.forwardslash.chevron.right"),
            (
                "标记情绪线索",
                "搭配 mood 标记，观察效率和心态的相关性。",
                "当情绪波动明显时，尝试记录触发事件，久而久之可以形成个人的节奏仪表盘。"
            , .pink, "brain.head.profile")
        ]

        let cards = tips.map { tip in
            Card(
                title: tip.title,
                subtitle: tip.subtitle,
                icon: tip.icon,
                accent: tip.accent,
                action: .showInfo(title: tip.title, message: tip.detail)
            )
        }

        return Section(
            title: "记录建议",
            subtitle: "借鉴 flomo 式的轻量笔记方法，持续迭代",
            cards: cards
        )
    }
}
