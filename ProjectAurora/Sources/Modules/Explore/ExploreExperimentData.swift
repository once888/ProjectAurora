import Foundation

struct ExploreExperiment: Identifiable, Hashable {
    let id: UUID = UUID()
    let title: String
    let category: ExperimentCategory
    let summary: String
    let tags: [String]
    let status: ExperimentStatus
    let primaryMetric: String
    let lastUpdated: Date

    enum ExperimentStatus: String {
        case ideation = "立项调研"
        case running = "进行中"
        case completed = "已完成"

        var displayName: String { rawValue }

        var symbolName: String {
            switch self {
            case .ideation: return "sparkles"
            case .running: return "chart.line.uptrend.xyaxis"
            case .completed: return "checkmark.seal.fill"
            }
        }
    }

    enum ExperimentCategory: String, CaseIterable {
        case onboarding = "引导与激活"
        case monetization = "变现策略"
        case retention = "留存增长"
        case ai = "AI 助手"
        case community = "社区运营"

        var displayName: String { rawValue }
    }
}

enum ExploreExperimentData {
    static let experiments: [ExploreExperiment] = [
        ExploreExperiment(
            title: "Paywall A/B 测试：故事 vs. 功能",
            category: .monetization,
            summary: "对比故事型文案与功能清单文案在试用转化率上的表现差异。",
            tags: ["A/B 测试", "文案优化", "付费墙"],
            status: .running,
            primaryMetric: "试用转化率 +12%",
            lastUpdated: RelativeDateFactory.daysAgo(2)
        ),
        ExploreExperiment(
            title: "新手引导任务链",
            category: .onboarding,
            summary: "实验三步任务链能否提升首日核心行为完成率。",
            tags: ["Onboarding", "任务引导", "激活率"],
            status: .running,
            primaryMetric: "D1 核心行为完成率 +18%",
            lastUpdated: RelativeDateFactory.hoursAgo(8)
        ),
        ExploreExperiment(
            title: "AI 日报助手",
            category: .ai,
            summary: "将任务清单自动归纳为语气亲和的日终总结，测试用户粘性。",
            tags: ["AI", "总结助手", "留存"],
            status: .ideation,
            primaryMetric: "等待首批访谈反馈",
            lastUpdated: RelativeDateFactory.daysAgo(6)
        ),
        ExploreExperiment(
            title: "社区挑战周",
            category: .community,
            summary: "围绕“深度工作”主题策划 7 天挑战，验证用户分享动力。",
            tags: ["社区活动", "UGC", "裂变"],
            status: .completed,
            primaryMetric: "分享帖增长 240%",
            lastUpdated: RelativeDateFactory.daysAgo(14)
        ),
        ExploreExperiment(
            title: "年度会员礼包",
            category: .monetization,
            summary: "限时提供年度 Plan + 专属模板，验证 ARPU 提升空间。",
            tags: ["定价策略", "限时活动"],
            status: .completed,
            primaryMetric: "ARPU +19%",
            lastUpdated: RelativeDateFactory.weeksAgo(5)
        ),
        ExploreExperiment(
            title: "番茄工作法模板集",
            category: .retention,
            summary: "针对高频番茄钟用户推出 12 组模板，测试活跃留存。",
            tags: ["工作流", "模板"],
            status: .running,
            primaryMetric: "W2 留存 +9%",
            lastUpdated: RelativeDateFactory.daysAgo(4)
        )
    ]
}

private enum RelativeDateFactory {
    static func hoursAgo(_ hours: Int) -> Date {
        Calendar.current.date(byAdding: .hour, value: -hours, to: Date()) ?? Date()
    }

    static func daysAgo(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
    }

    static func weeksAgo(_ weeks: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -(weeks * 7), to: Date()) ?? Date()
    }
}
