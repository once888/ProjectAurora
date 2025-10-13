import Foundation

/// Represents the concrete language the home feed can render content in.
enum ContentLanguage: Equatable {
    case english
    case simplifiedChinese

    static func from(locale: Locale) -> ContentLanguage {
        let languageIdentifier: String?

        if #available(iOS 16.0, macOS 13.0, watchOS 9.0, tvOS 16.0, *) {
            if let languageCode = locale.language.languageCode {
                languageIdentifier = languageCode.identifier.lowercased()
            } else {
                languageIdentifier = nil
            }
        } else {
            languageIdentifier = locale.languageCode?.lowercased()
        }

        if let identifier = languageIdentifier, identifier.hasPrefix("zh") {
            return .simplifiedChinese
        }

        return .english
    }
}

/// User-facing options for choosing the app language.
enum AppLanguageOption: String, CaseIterable, Identifiable {
    case system
    case english
    case simplifiedChinese

    var id: String { rawValue }

    /// Display name shown in the UI.
    var displayName: String {
        switch self {
        case .system:
            return "跟随系统"
        case .english:
            return "English"
        case .simplifiedChinese:
            return "简体中文"
        }
    }

    /// Resolve the concrete language respecting the user's choice and system locale.
    func resolvedContentLanguage(current: Locale = .current) -> ContentLanguage {
        switch self {
        case .system:
            return ContentLanguage.from(locale: current)
        case .english:
            return .english
        case .simplifiedChinese:
            return .simplifiedChinese
        }
    }

    /// Fallback-safe constructor from a persisted raw value.
    static func from(rawValue: String) -> AppLanguageOption {
        AppLanguageOption(rawValue: rawValue) ?? .system
    }
}
