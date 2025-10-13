import Foundation
import Combine

@MainActor
final class TemplateWizardViewModel: ObservableObject {
    enum Step: Int, CaseIterable {
        case chooseTemplate
        case configure
        case review

        var title: String {
            switch self {
            case .chooseTemplate:
                return "选择模板"
            case .configure:
                return "配置细节"
            case .review:
                return "确认设置"
            }
        }
    }

    struct TodoDraft {
        var variantID: String?
        var defaultGroup: DefaultGroup = .personal
        var enablePomodoro: Bool = true
        var reminderTime: Date = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()

        enum DefaultGroup: String, CaseIterable, Identifiable {
            case personal
            case work
            case study

            var id: String { rawValue }

            var displayName: String {
                switch self {
                case .personal: return "生活"
                case .work: return "工作"
                case .study: return "学习"
                }
            }
        }
    }

    struct FinanceDraft {
        var variantID: String?
        var currency: Currency = .cny
        var enableAutoExchange: Bool = true
        var budgetCycle: BudgetCycle = .monthly

        enum Currency: String, CaseIterable, Identifiable {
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

        enum BudgetCycle: String, CaseIterable, Identifiable {
            case weekly
            case monthly

            var id: String { rawValue }

            var displayName: String {
                switch self {
                case .weekly: return "按周"
                case .monthly: return "按月"
                }
            }
        }
    }

    struct JournalDraft {
        var variantID: String?
        var entryMode: EntryMode = .mixed
        var privacyMode: PrivacyMode = .localLock
        var theme: ThemeOption = .dusk
        var reminderTime: Date = Calendar.current.date(bySettingHour: 21, minute: 30, second: 0, of: Date()) ?? Date()

        enum EntryMode: String, CaseIterable, Identifiable {
            case text
            case mixed
            case audio

            var id: String { rawValue }

            var displayName: String {
                switch self {
                case .text: return "纯文字"
                case .mixed: return "图文"
                case .audio: return "语音"
                }
            }
        }

        enum PrivacyMode: String, CaseIterable, Identifiable {
            case localLock
            case cloudSync

            var id: String { rawValue }

            var displayName: String {
                switch self {
                case .localLock: return "本地加密"
                case .cloudSync: return "云同步"
                }
            }
        }

        enum ThemeOption: String, CaseIterable, Identifiable {
            case dawn
            case dusk
            case midnight

            var id: String { rawValue }

            var displayName: String {
                switch self {
                case .dawn: return "晨光"
                case .dusk: return "薄暮"
                case .midnight: return "午夜"
                }
            }
        }
    }

    struct PricingDraft {
        struct Plan: Identifiable, Hashable {
            let cycle: TemplatePricingBillingCycle
            var isEnabled: Bool
            var amount: Double

            var id: TemplatePricingBillingCycle { cycle }
        }

        var currency: TemplatePricingCurrency = .cny
        var plans: [Plan] = [
            Plan(cycle: .monthly, isEnabled: true, amount: 28.0),
            Plan(cycle: .yearly, isEnabled: true, amount: 198.0),
            Plan(cycle: .oneTime, isEnabled: false, amount: 398.0)
        ]
        var defaultCycle: TemplatePricingBillingCycle = .monthly

        var activePlans: [Plan] {
            plans.filter { $0.isEnabled && $0.amount > 0 }
        }

        var resolvedDefaultCycle: TemplatePricingBillingCycle? {
            guard let firstActive = activePlans.first else { return nil }
            if activePlans.contains(where: { $0.cycle == defaultCycle }) {
                return defaultCycle
            }
            return firstActive.cycle
        }

        mutating func update(plan: Plan) {
            guard let idx = plans.firstIndex(where: { $0.cycle == plan.cycle }) else { return }
            plans[idx] = plan
        }
    }

    @Published var currentStep: Step = .chooseTemplate
    @Published var selectedTemplate: TemplateType?
    @Published var todoDraft = TodoDraft()
    @Published var financeDraft = FinanceDraft()
    @Published var journalDraft = JournalDraft()
    @Published var pricingDraft = PricingDraft()
    @Published var isBusy: Bool = false
    let templates: [TemplatePack]

    private let templateRepository: TemplatePackRepository
    private let now: () -> Date

    init(templateRepository: TemplatePackRepository, now: @escaping () -> Date = Date.init) {
        self.templateRepository = templateRepository
        self.templates = templateRepository.availableTemplates()
        self.now = now

        if let first = templates.first {
            selectedTemplate = first.type
            updateDefaultVariant(for: first.type)
        }
    }

    func updateDefaultVariant(for type: TemplateType) {
        guard let template = templateRepository.template(for: type) else { return }
        let defaultVariant = template.variants.first?.id
        switch type {
        case .todo:
            todoDraft.variantID = defaultVariant
        case .finance:
            financeDraft.variantID = defaultVariant
        case .journal:
            journalDraft.variantID = defaultVariant
        }
    }

    func canAdvance() -> Bool {
        switch currentStep {
        case .chooseTemplate:
            return selectedTemplate != nil
        case .configure:
            return !pricingDraft.activePlans.isEmpty
        case .review:
            return false
        }
    }

    func advance() {
        guard canAdvance(), let stepIndex = Step.allCases.firstIndex(of: currentStep) else { return }
        let nextIndex = min(stepIndex + 1, Step.allCases.count - 1)
        currentStep = Step.allCases[nextIndex]
    }

    func goBack() {
        guard let stepIndex = Step.allCases.firstIndex(of: currentStep) else { return }
        let previousIndex = max(stepIndex - 1, 0)
        currentStep = Step.allCases[previousIndex]
    }

    func buildPreference() -> UserTemplatePreference? {
        guard let template = selectedTemplate else { return nil }
        let timestamp = now()

        switch template {
        case .todo:
            let reminderComponents = Calendar.current.dateComponents([.hour, .minute], from: todoDraft.reminderTime)
            var settings: [String: AnyCodable] = [
                "defaultGroup": AnyCodable(.string(todoDraft.defaultGroup.rawValue)),
                "enablePomodoro": AnyCodable(.bool(todoDraft.enablePomodoro)),
                "brandTheme": AnyCodable(.string(BrandThemeProvider.defaultTheme(for: .todo).id))
            ]
            settings.merge(pricingSettings()) { current, _ in current }
            return UserTemplatePreference(
                selectedTemplate: .todo,
                selectedVariantID: todoDraft.variantID,
                reminderTimeComponents: reminderComponents,
                extraSettings: settings,
                createdAt: timestamp,
                updatedAt: timestamp
            )
        case .finance:
            var settings: [String: AnyCodable] = [
                "currency": AnyCodable(.string(financeDraft.currency.rawValue)),
                "enableAutoExchange": AnyCodable(.bool(financeDraft.enableAutoExchange)),
                "budgetCycle": AnyCodable(.string(financeDraft.budgetCycle.rawValue)),
                "brandTheme": AnyCodable(.string(BrandThemeProvider.defaultTheme(for: .finance).id))
            ]
            settings.merge(pricingSettings()) { current, _ in current }
            return UserTemplatePreference(
                selectedTemplate: .finance,
                selectedVariantID: financeDraft.variantID,
                reminderTimeComponents: nil,
                extraSettings: settings,
                createdAt: timestamp,
                updatedAt: timestamp
            )
        case .journal:
            let reminderComponents = Calendar.current.dateComponents([.hour, .minute], from: journalDraft.reminderTime)
            let brandThemeID: String
            switch journalDraft.theme {
            case .dawn:
                brandThemeID = "brand.journal.dawn"
            case .dusk:
                brandThemeID = "brand.journal.dusk"
            case .midnight:
                brandThemeID = BrandThemeProvider.defaultTheme(for: .journal).id
            }
            var settings: [String: AnyCodable] = [
                "entryMode": AnyCodable(.string(journalDraft.entryMode.rawValue)),
                "privacyMode": AnyCodable(.string(journalDraft.privacyMode.rawValue)),
                "theme": AnyCodable(.string(journalDraft.theme.rawValue)),
                "brandTheme": AnyCodable(.string(brandThemeID))
            ]
            settings.merge(pricingSettings()) { current, _ in current }
            return UserTemplatePreference(
                selectedTemplate: .journal,
                selectedVariantID: journalDraft.variantID,
                reminderTimeComponents: reminderComponents,
                extraSettings: settings,
                createdAt: timestamp,
                updatedAt: timestamp
            )
        }
    }

    private func pricingSettings() -> [String: AnyCodable] {
        var settings: [String: AnyCodable] = [
            "pricingCurrency": AnyCodable(.string(pricingDraft.currency.rawValue))
        ]

        let activePlans = pricingDraft.activePlans
        for plan in pricingDraft.plans {
            let enabledKey = "pricing_\(plan.cycle.storageKey)_enabled"
            settings[enabledKey] = AnyCodable(.bool(plan.isEnabled && plan.amount > 0))

            let amountKey = "pricing_\(plan.cycle.storageKey)_amount"
            if plan.amount > 0 {
                settings[amountKey] = AnyCodable(.double(plan.amount))
            }
        }

        if let defaultCycle = pricingDraft.resolvedDefaultCycle ?? activePlans.first?.cycle {
            settings["pricingDefaultCycle"] = AnyCodable(.string(defaultCycle.rawValue))
        }

        if let primaryPlan = pricingDraft.resolvedDefaultCycle.flatMap({ cycle in
            activePlans.first(where: { $0.cycle == cycle })
        }) ?? activePlans.first {
            settings["pricingAmount"] = AnyCodable(.double(primaryPlan.amount))
            settings["pricingBillingCycle"] = AnyCodable(.string(primaryPlan.cycle.rawValue))
        }

        return settings
    }
}
