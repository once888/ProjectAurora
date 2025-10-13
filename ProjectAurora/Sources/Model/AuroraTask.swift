import Foundation

/// Domain model describing a single developer journal entry.
/// Stores lightweight metadata so entries can be grouped、搜索并本地持久化。
struct JournalEntry: Identifiable, Codable, Hashable {

    enum Mood: String, Codable, CaseIterable {
        case energized
        case focused
        case neutral
        case blocked
        case exhausted

        var displayName: String {
            switch self {
            case .energized: return "充电完成"
            case .focused: return "专注"
            case .neutral: return "正常"
            case .blocked: return "受阻"
            case .exhausted: return "疲惫"
            }
        }

        var symbolName: String {
            switch self {
            case .energized: return "sun.max.fill"
            case .focused: return "target"
            case .neutral: return "circle.dotted"
            case .blocked: return "bolt.trianglebadge.exclamationmark"
            case .exhausted: return "cloud.drizzle.fill"
            }
        }
    }

    var id: UUID
    var title: String
    var body: String
    var createdAt: Date
    var lastEditedAt: Date
    var mood: Mood?
    var tags: [String]
    var isPinned: Bool

    init(
        id: UUID = UUID(),
        title: String,
        body: String,
        createdAt: Date = Date(),
        lastEditedAt: Date = Date(),
        mood: Mood? = nil,
        tags: [String] = [],
        isPinned: Bool = false
    ) {
        self.id = id
        self.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        self.body = body.trimmingCharacters(in: .whitespacesAndNewlines)
        self.createdAt = createdAt
        self.lastEditedAt = lastEditedAt
        self.mood = mood
        self.tags = tags.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        self.isPinned = isPinned
    }

    var wordCount: Int {
        body.split { $0.isWhitespace || $0.isNewline }.count
    }

    var excerpt: String {
        if body.count <= 120 {
            return body
        }
        let index = body.index(body.startIndex, offsetBy: 120)
        return String(body[..<index]) + "…"
    }

    var tagLine: String {
        tags.map { "#\($0)" }.joined(separator: " ")
    }

    func updatingBody(_ newBody: String) -> JournalEntry {
        JournalEntry(
            id: id,
            title: title,
            body: newBody,
            createdAt: createdAt,
            lastEditedAt: Date(),
            mood: mood,
            tags: tags,
            isPinned: isPinned
        )
    }
}

extension JournalEntry {
    /// Seed data used by previews and首次运行体验。
    static let sampleData: [JournalEntry] = [
        JournalEntry(
            title: "每日 Standup 回顾",
            body: """
09:30 站会记录：
- Platform 团队今天合并了新的日志链路，需要在 SDK 中补上字段映射。
- 客户 A 反馈指标滞后 2 小时，排查方向：先对比 Ingest 节点延迟，再看缓存命中率。
- 自己今天目标：完成 Dev Diary 模块的草稿编辑页，并测试离线缓存。
""",
            mood: .focused,
            tags: ["standup", "sync"]
        ),
        JournalEntry(
            title: "Flomo 风格的轻量记录",
            body: """
午休时想到的设计：把开发日记拆成「问题、洞察、下一步」。保持句子短小，方便回溯。UI 保持留白，用颜色区分情绪。
""",
            mood: .energized,
            tags: ["design", "idea"]
        ),
        JournalEntry(
            title: "Bugfix 复盘",
            body: """
问题：加载 Discover 页面时列表偶尔空白。
排查：发现是 CoreData fetch request 中的 sort key 写错，导致 orderIndex 无法命中。
解决：改为按创建时间倒序 + pinned 置顶，同时补了单元测试。
经验：调试时加了 in-memory store，复刻速度提升。
""",
            mood: .neutral,
            tags: ["bugfix", "coredata"]
        )
    ]
}
