import Foundation

/// 模板驱动的首页信息流 ViewModel。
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
            case openTask(UUID)
            case showInfo(title: String, message: String)
            case showPendingTasks([AuroraTask])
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

    @Published private(set) var heroTitle: String = "欢迎回来"
    @Published private(set) var heroSubtitle: String = "用番茄工作法规划好你的一天"
    @Published private(set) var sections: [Section] = []
    @Published private(set) var activeTheme: BrandThemeProfile = BrandThemeProvider.defaultTheme(for: .todo)

    private let calendar = Calendar.current

    func applyTemplateContext(templatePack: TemplatePack?, preference: UserTemplatePreference?) {
        guard let templatePack else {
            activeTheme = BrandThemeProvider.defaultTheme(for: .todo)
            return
        }
        activeTheme = resolveTheme(for: templatePack.type, preference: preference)
    }

    func refresh(with tasks: [AuroraTask]) {
        let pendingCount = tasks.filter { !$0.isCompleted }.count
        if pendingCount == 0 {
            heroTitle = "全部完成，棒极了！"
            heroSubtitle = "花点时间回顾今日成果，或计划新的目标。"
        } else {
            heroTitle = "还有 \(pendingCount) 个待办等待推进"
            heroSubtitle = "挑选一个最重要的任务，开启下一轮番茄吧。"
        }

        sections = buildSections(for: tasks)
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

    private func buildSections(for tasks: [AuroraTask]) -> [Section] {
        var result: [Section] = []

        result.append(buildOverviewSection(for: tasks))

        if let priority = buildPrioritySection(for: tasks) {
            result.append(priority)
        }

        result.append(buildHabitSection())

        return result
    }

    private func buildOverviewSection(for tasks: [AuroraTask]) -> Section {
        let pending = tasks.filter { !$0.isCompleted }
        let completedToday = tasks.filter { task in
            guard task.isCompleted, let finished = task.completedAt else { return false }
            return calendar.isDateInToday(finished)
        }.count

        let totalPomodoros = tasks.reduce(0) { $0 + max(0, $1.completedPomodoros) }
        let targetPomodoros = tasks.reduce(0) { $0 + max(0, $1.targetPomodoros) }
        let focusMinutes = tasks.reduce(0) { acc, task in
            acc + max(0, task.completedPomodoros) * max(5, task.focusDurationMinutes)
        }

        let pomodoroSubtitle: String
        if targetPomodoros > 0 {
            pomodoroSubtitle = "\(totalPomodoros)/\(targetPomodoros) 次番茄 · \(focusMinutes) 分钟专注"
        } else {
            pomodoroSubtitle = "\(totalPomodoros) 次番茄 · \(focusMinutes) 分钟专注"
        }

        let completedMessage: String
        if completedToday == 0 {
            completedMessage = "今天还没有完成的任务。尝试先完成一个番茄，再逐步巩固良好的节奏。"
        } else {
            completedMessage = "今天已经完成 \(completedToday) 个任务，继续保持势头，挑选一个短期可完成的目标继续推进。"
        }

        let pomodoroMessage = "累计完成 \(totalPomodoros) 次番茄，共计 \(focusMinutes) 分钟专注时间。总结一下每个番茄的产出，有助于后续改进。"

        let cards: [Card] = [
            Card(
                title: "待办任务",
                subtitle: "\(pending.count) 项等待完成",
                icon: "list.bullet.circle.fill",
                accent: .blue,
                action: .showPendingTasks(pending)
            ),
            Card(
                title: "今日完成",
                subtitle: "\(completedToday) 项已完成",
                icon: "checkmark.circle.fill",
                accent: .green,
                action: .showInfo(title: "今日完成", message: completedMessage)
            ),
            Card(
                title: "番茄统计",
                subtitle: pomodoroSubtitle,
                icon: "timer",
                accent: .orange,
                action: .showInfo(title: "番茄统计", message: pomodoroMessage)
            )
        ]

        return Section(title: "任务概览", subtitle: "掌握今日进度，及时调整节奏", cards: cards)
    }

    private func buildPrioritySection(for tasks: [AuroraTask]) -> Section? {
        let activeTasks = tasks
            .filter { !$0.isCompleted }
            .sorted { lhs, rhs in
                let remainingL = max(lhs.targetPomodoros - lhs.completedPomodoros, 0)
                let remainingR = max(rhs.targetPomodoros - rhs.completedPomodoros, 0)
                if remainingL == remainingR {
                    return lhs.completedPomodoros < rhs.completedPomodoros
                }
                return remainingL < remainingR
            }
            .prefix(3)

        guard !activeTasks.isEmpty else { return nil }

        let cards = activeTasks.enumerated().map { index, task -> Card in
            let remaining = max(task.targetPomodoros - task.completedPomodoros, 0)
            let subtitle: String
            if remaining > 0 {
                subtitle = "还需 \(remaining) 次番茄 · 每次 \(task.focusDurationMinutes) 分钟"
            } else {
                subtitle = "准备收尾这项任务"
            }
            let accents: [Card.Accent] = [.purple, .pink, .green]
            return Card(
                title: task.title,
                subtitle: subtitle,
                icon: "sparkles",
                accent: accents[index % accents.count],
                action: .openTask(task.id)
            )
        }

        return Section(title: "优先任务", subtitle: "从这些高价值事项开始，保持专注", cards: Array(cards))
    }

    private func buildHabitSection() -> Section {
        let tips: [(title: String, subtitle: String, detail: String, accent: Card.Accent, icon: String)] = [
            (
                "规划时间块",
                "为最重要的任务预留 60-90 分钟专注时间。",
                "在每天的日程中预留一段固定的高价值时间块，将手机静音、关闭聊天工具，确保那段时间只用于推进最重要的目标。",
                .blue,
                "calendar.badge.clock"
            ),
            (
                "拆分下一步",
                "把任务切成 1-2 个番茄即可完成的小目标。",
                "将任务拆分成更小的行动：写下最具体的第一步、准备好所需资料，让自己可以立刻开始，不给拖延留空间。",
                .orange,
                "square.and.pencil"
            ),
            (
                "及时复盘",
                "完成后记录收获与困难，持续优化流程。",
                "番茄结束后花 1 分钟写下学到的内容、遇到的阻碍，并记录下一步的改进计划，让产出持续复利。",
                .purple,
                "book.closed.fill"
            )
        ]

        let cards: [Card] = tips.map { tip in
            Card(
                title: tip.title,
                subtitle: tip.subtitle,
                icon: tip.icon,
                accent: tip.accent,
                action: .showInfo(title: tip.title, message: tip.detail)
            )
        }

        return Section(title: "效率建议", subtitle: "实践番茄工作法的最佳习惯", cards: cards)
    }
}
