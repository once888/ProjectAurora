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
        [makeTodoPack(), makeFinancePack(), makeJournalPack()]
    }

    static func makeTodoPack() -> TemplatePack {
        TemplatePack(
            id: "template.todo",
            type: .todo,
            layoutPreset: "todo-focus",
            featureFlags: ["kanban", "pomodoro", "habit"],
            sampleData: [
                "tasks": AnyCodable(.int(12)),
                "focusMinutes": AnyCodable(.int(150)),
                "habitStreak": AnyCodable(.int(5))
            ],
            insightCards: [
                TemplatePreviewHighlight(title: "今日待办", subtitle: "使用分组快速整理工作/生活", systemImageName: "checkmark.circle"),
                TemplatePreviewHighlight(title: "专注番茄钟", subtitle: "记录专注分钟数并生成报表", systemImageName: "timer"),
                TemplatePreviewHighlight(title: "习惯追踪", subtitle: "保持关键习惯连续打卡", systemImageName: "flame.fill")
            ],
            variants: [
                TemplateVariantOption(id: "todo.list", title: "清单模式", description: "传统列表，适合快速添加与批量完成"),
                TemplateVariantOption(id: "todo.gtd", title: "GTD 模式", description: "捕捉-整理-执行，适合知识工作者"),
                TemplateVariantOption(id: "todo.kanban", title: "看板模式", description: "拖拽卡片管理多项目进度")
            ]
        )
    }

    static func makeFinancePack() -> TemplatePack {
        TemplatePack(
            id: "template.finance",
            type: .finance,
            layoutPreset: "finance-pulse",
            featureFlags: ["budget", "multi-currency", "reports"],
            sampleData: [
                "monthlySpend": AnyCodable(.double(3620.5)),
                "budgetUsage": AnyCodable(.double(0.68)),
                "accounts": AnyCodable(.int(4))
            ],
            insightCards: [
                TemplatePreviewHighlight(title: "预算进度", subtitle: "实时追踪每个分类的消费情况", systemImageName: "chart.pie.fill"),
                TemplatePreviewHighlight(title: "资产总览", subtitle: "多账户合并查看现金流", systemImageName: "dollarsign.arrow.circlepath"),
                TemplatePreviewHighlight(title: "报表输出", subtitle: "一键导出 PDF 与 CSV 报表", systemImageName: "doc.on.doc")
            ],
            variants: [
                TemplateVariantOption(id: "finance.manual", title: "手动记账", description: "键入金额与分类，适合日常开支"),
                TemplateVariantOption(id: "finance.ocr", title: "OCR 收据", description: "拍照识别账单，自动录入字段"),
                TemplateVariantOption(id: "finance.import", title: "对账单导入", description: "导入银行/支付宝对账单")
            ]
        )
    }

    static func makeJournalPack() -> TemplatePack {
        TemplatePack(
            id: "template.journal",
            type: .journal,
            layoutPreset: "journal-waves",
            featureFlags: ["mood", "media", "insights"],
            sampleData: [
                "entries": AnyCodable(.int(42)),
                "streak": AnyCodable(.int(7)),
                "positiveMood": AnyCodable(.double(0.62))
            ],
            insightCards: [
                TemplatePreviewHighlight(title: "情绪热力图", subtitle: "自动生成一周心情变化", systemImageName: "waveform.path.ecg"),
                TemplatePreviewHighlight(title: "写作提示", subtitle: "每日三问，激活创作灵感", systemImageName: "lightbulb"),
                TemplatePreviewHighlight(title: "多媒体记录", subtitle: "图文音频一站式保存", systemImageName: "mic.and.signal.meter"),
            ],
            variants: [
                TemplateVariantOption(id: "journal.text", title: "文字日记", description: "专注文字记录和标签分类"),
                TemplateVariantOption(id: "journal.mixed", title: "图文混排", description: "支持插入照片与引用"),
                TemplateVariantOption(id: "journal.audio", title: "语音日记", description: "语音转写情绪分析")
            ]
        )
    }
}
