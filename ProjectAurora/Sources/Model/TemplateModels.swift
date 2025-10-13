import Foundation

enum TemplateType: String, Codable, CaseIterable, Identifiable {
    case todo
    case finance
    case journal

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .todo:
            return "Todo"
        case .finance:
            return "记账"
        case .journal:
            return "日记"
        }
    }

    var marketingTitle: String {
        switch self {
        case .todo:
            return "任务与专注"
        case .finance:
            return "个人记账助手"
        case .journal:
            return "情绪与日记"
        }
    }

    var marketingSubtitle: String {
        switch self {
        case .todo:
            return "看板、清单与番茄钟，一次搞定日常效率管理。"
        case .finance:
            return "预算、资产与报表，30 秒快速记账并洞察现金流。"
        case .journal:
            return "文字、图文、语音全记录，帮你读懂每一次心情波动。"
        }
    }

    /// 付费墙展示用的特性名称，用于拼接文案
    var paywallFeatureName: String {
        switch self {
        case .todo:
            return "Todo List"
        case .finance:
            return "记账助手"
        case .journal:
            return "日记本"
        }
    }

    /// 当模板缺少高亮配置时的默认卖点数据
    var defaultPaywallHighlightSeeds: [(icon: String, title: String, subtitle: String)] {
        switch self {
        case .todo:
            return [
                ("checkmark.circle", "智能清单与分组", "从日常到项目，自动整理优先级"),
                ("timer", "番茄钟聚焦模式", "记录专注时长并生成复盘报表"),
                ("flame.fill", "习惯追踪", "保持关键习惯连续打卡不掉线")
            ]
        case .finance:
            return [
                ("chart.pie.fill", "预算动态预警", "实时掌握各分类的消费趋势"),
                ("dollarsign.arrow.circlepath", "多账户合并", "一站式查看现金流与资产负债"),
                ("doc.on.doc", "一键报表导出", "支持 PDF / CSV 分享分析")
            ]
        case .journal:
            return [
                ("waveform.path.ecg", "情绪热力图", "自动识别一周心情波动"),
                ("lightbulb", "每日写作提示", "灵感卡片唤起表达欲"),
                ("mic.and.signal.meter", "多媒体记录", "语音、图文一站式留存")
            ]
        }
    }
}

struct TemplateVariantOption: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let description: String
}

struct TemplatePreviewHighlight: Identifiable, Codable, Hashable {
    let id: UUID = UUID()
    let title: String
    let subtitle: String
    let systemImageName: String
}

struct TemplatePack: Identifiable, Codable, Hashable {
    let id: String
    let type: TemplateType
    let layoutPreset: String
    let featureFlags: [String]
    let sampleData: [String: AnyCodable]
    let insightCards: [TemplatePreviewHighlight]
    let variants: [TemplateVariantOption]
}

struct UserTemplatePreference: Codable, Equatable {
    var selectedTemplate: TemplateType
    var selectedVariantID: String?
    var reminderTimeComponents: DateComponents?
    var extraSettings: [String: AnyCodable]
    var createdAt: Date
    var updatedAt: Date

    static let storageKey = "UserTemplatePreference"
}

enum TemplatePricingBillingCycle: String, Codable, CaseIterable, Identifiable {
    case oneTime
    case monthly
    case yearly

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .oneTime: return "一次性买断"
        case .monthly: return "按月订阅"
        case .yearly: return "按年订阅"
        }
    }

    var analyticsTag: String {
        switch self {
        case .oneTime: return "one_time"
        case .monthly: return "monthly"
        case .yearly: return "yearly"
        }
    }

    var storageKey: String {
        switch self {
        case .oneTime: return "oneTime"
        case .monthly: return "monthly"
        case .yearly: return "yearly"
        }
    }
}

enum TemplatePricingCurrency: String, Codable, CaseIterable, Identifiable {
    case cny
    case usd
    case eur

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .cny: return "¥"
        case .usd: return "$"
        case .eur: return "€"
        }
    }

    var displayName: String {
        switch self {
        case .cny: return "人民币"
        case .usd: return "美元"
        case .eur: return "欧元"
        }
    }
}

struct TemplatePricingPlan: Codable, Equatable {
    let amount: Double
    let currency: TemplatePricingCurrency
    let billingCycle: TemplatePricingBillingCycle
}

extension TemplatePricingPlan: Identifiable {
    var id: TemplatePricingBillingCycle { billingCycle }
}

struct TemplatePricingConfiguration: Equatable {
    let currency: TemplatePricingCurrency
    let plans: [TemplatePricingPlan]
    let defaultCycle: TemplatePricingBillingCycle?

    var defaultPlan: TemplatePricingPlan? {
        if let defaultCycle,
           let matched = plans.first(where: { $0.billingCycle == defaultCycle }) {
            return matched
        }
        return plans.first
    }
}

extension UserTemplatePreference {
    var isPomodoroEnabled: Bool {
        extraSettings["enablePomodoro"]?.boolValue ?? true
    }

    var pricingConfiguration: TemplatePricingConfiguration? {
        guard let currencyRaw = extraSettings["pricingCurrency"]?.stringValue,
              let currency = TemplatePricingCurrency(rawValue: currencyRaw) else {
            return nil
        }

        var enabledPlans: [TemplatePricingPlan] = []
        for cycle in TemplatePricingBillingCycle.allCases {
            let enabledKey = "pricing_\(cycle.storageKey)_enabled"
            let amountKey = "pricing_\(cycle.storageKey)_amount"

            let isEnabled: Bool
            if let enabledValue = extraSettings[enabledKey]?.boolValue {
                isEnabled = enabledValue
            } else {
                // Backward compatibility: if legacy amount exists and matches the cycle, treat as enabled
                if let legacyBilling = extraSettings["pricingBillingCycle"]?.stringValue,
                   legacyBilling == cycle.rawValue,
                   extraSettings["pricingAmount"]?.doubleValue != nil {
                    isEnabled = true
                } else {
                    isEnabled = false
                }
            }

            guard isEnabled else { continue }

            let amount: Double?
            if let legacyAmount = extraSettings["pricingAmount"]?.doubleValue,
               extraSettings["pricingBillingCycle"]?.stringValue == cycle.rawValue {
                amount = legacyAmount
            } else {
                amount = extraSettings[amountKey]?.doubleValue
            }

            guard let resolvedAmount = amount else { continue }

            enabledPlans.append(
                TemplatePricingPlan(
                    amount: resolvedAmount,
                    currency: currency,
                    billingCycle: cycle
                )
            )
        }

        guard !enabledPlans.isEmpty else { return nil }

        let defaultCycleRaw: String? = extraSettings["pricingDefaultCycle"]?.stringValue
        let defaultCycle = defaultCycleRaw.flatMap { TemplatePricingBillingCycle(rawValue: $0) }

        return TemplatePricingConfiguration(
            currency: currency,
            plans: enabledPlans,
            defaultCycle: defaultCycle
        )
    }

    var pricingPlan: TemplatePricingPlan? {
        if let configuration = pricingConfiguration {
            return configuration.defaultPlan
        }

        guard let amountValue = extraSettings["pricingAmount"]?.doubleValue,
              let currencyRaw = extraSettings["pricingCurrency"]?.stringValue,
              let billingRaw = extraSettings["pricingBillingCycle"]?.stringValue,
              let currency = TemplatePricingCurrency(rawValue: currencyRaw),
              let billing = TemplatePricingBillingCycle(rawValue: billingRaw) else {
            return nil
        }

        return TemplatePricingPlan(amount: amountValue, currency: currency, billingCycle: billing)
    }
}

/// Wrapper that allows us to stash heterogenous values inside dictionaries while still remaining Codable.
/// Inspired by Swift Forums discussion: https://forums.swift.org/t/heterogeneous-collections-and-codable/12288
struct AnyCodable: Codable, Hashable {
    enum Value: Hashable {
        case string(String)
        case int(Int)
        case double(Double)
        case bool(Bool)
        case date(Date)

        var primitive: Any {
            switch self {
            case .string(let string): return string
            case .int(let int): return int
            case .double(let double): return double
            case .bool(let bool): return bool
            case .date(let date): return date
            }
        }
    }

    let value: Value

    init(_ value: Value) {
        self.value = value
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let string = try? container.decode(String.self) {
            self.init(.string(string))
        } else if let int = try? container.decode(Int.self) {
            self.init(.int(int))
        } else if let double = try? container.decode(Double.self) {
            self.init(.double(double))
        } else if let bool = try? container.decode(Bool.self) {
            self.init(.bool(bool))
        } else if let date = try? container.decode(Date.self) {
            self.init(.date(date))
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unsupported type")
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch value {
        case .string(let string):
            try container.encode(string)
        case .int(let int):
            try container.encode(int)
        case .double(let double):
            try container.encode(double)
        case .bool(let bool):
            try container.encode(bool)
        case .date(let date):
            try container.encode(date)
        }
    }
}
