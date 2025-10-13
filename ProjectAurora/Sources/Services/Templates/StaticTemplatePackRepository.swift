import Foundation

struct StaticTemplatePackRepository: TemplatePackRepository {
    private let templates: [TemplatePack]

    init() {
        templates = Self.makeDefaultTemplates()
    }

    func availableTemplates() -> [TemplatePack] {
        templates
    }

    func template(for type: TemplateType) -> TemplatePack? {
        templates.first(where: { $0.type == type })
    }
}

private extension StaticTemplatePackRepository {
    static func makeDefaultTemplates() -> [TemplatePack] {
        [makeDeveloperJournalPack()]
    }

    static func makeDeveloperJournalPack() -> TemplatePack {
        TemplatePack(
            id: "template.devjournal",
            type: .journal,
            layoutPreset: "dev-journal",
            featureFlags: ["timeline", "mood", "tags"],
            sampleData: [
                "entries": AnyCodable(.int(128)),
                "streak": AnyCodable(.int(12)),
                "weeklyWordCount": AnyCodable(.int(5620))
            ],
            insightCards: [
                TemplatePreviewHighlight(title: "今日亮点", subtitle: "快速回顾置顶条目与最新进展", systemImageName: "sparkles"),
                TemplatePreviewHighlight(title: "标签脉络", subtitle: "按照主题与问题聚类，方便跨天检索", systemImageName: "number.circle"),
                TemplatePreviewHighlight(title: "情绪雷达", subtitle: "追踪开发心态，识别效率波动原因", systemImageName: "waveform.path.ecg")
            ],
            variants: [
                TemplateVariantOption(id: "journal.lightweight", title: "轻量闪记", description: "flomo 风格，秒速落笔、不打断上下文"),
                TemplateVariantOption(id: "journal.structured", title: "结构化复盘", description: "「问题/洞察/下一步」三段式，适合复杂排查"),
                TemplateVariantOption(id: "journal.weekly", title: "周报助手", description: "自动汇总标签、字数与情绪，输出周报素材")
            ]
        )
    }
}
