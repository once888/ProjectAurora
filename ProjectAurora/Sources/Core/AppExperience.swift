import Foundation

/// Central place to describe which product experience is currently active.
/// This makes it easy to switch到未来的日记或记事本体验，而无需侵入式地修改多处代码。
enum AppExperience {
    /// 当前重点打造的项目。后续切换日记或记事本时，只需在这里调整。
    static let activeProject: TemplateType = .journal

    /// 引导完成后默认注入的模板偏好配置。
    static func defaultTemplatePreference(now: Date = Date()) -> UserTemplatePreference {
        let baseSettings: [String: AnyCodable]
        switch activeProject {
        case .todo:
            baseSettings = [
                "enablePomodoro": AnyCodable(.bool(true)),
                "defaultGroup": AnyCodable(.string("生活")),
                "pricingCurrency": AnyCodable(.string(TemplatePricingCurrency.cny.rawValue))
            ]
        case .finance:
            baseSettings = [
                "currency": AnyCodable(.string("cny")),
                "pricingCurrency": AnyCodable(.string(TemplatePricingCurrency.cny.rawValue))
            ]
        case .journal:
            baseSettings = [
                "entryMode": AnyCodable(.string("developer")),
                "defaultMood": AnyCodable(.string(JournalEntry.Mood.neutral.rawValue)),
                "pricingCurrency": AnyCodable(.string(TemplatePricingCurrency.cny.rawValue))
            ]
        }

        return UserTemplatePreference(
            selectedTemplate: activeProject,
            selectedVariantID: defaultVariantID,
            reminderTimeComponents: defaultReminderTime,
            extraSettings: baseSettings,
            createdAt: now,
            updatedAt: now
        )
    }

    static var defaultReminderTime: DateComponents {
        switch activeProject {
        case .todo:
            return DateComponents(hour: 8, minute: 0)
        case .finance:
            return DateComponents(hour: 20, minute: 30)
        case .journal:
            return DateComponents(hour: 22, minute: 0)
        }
    }

    static var defaultVariantID: String? {
        switch activeProject {
        case .todo:
            return "todo.list"
        case .finance:
            return "finance.manual"
        case .journal:
            return "journal.structured"
        }
    }
}
