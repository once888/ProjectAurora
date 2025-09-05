import SwiftUI

/// `Theme` 是 Project Aurora 的视觉识别引擎。
///
/// 它定义了应用程序中所有UI元素的样式，包括颜色、字体、间距和圆角。
/// 通过集中管理这些样式，我们可以轻松地在整个应用中保持视觉一致性，
/// 并且未来可以实现一键切换不同的主题（例如，暗夜模式、科技蓝主题等）。
enum Theme {
    
    /// 颜色集
    enum Colors {
        // 使用系统语义颜色以便自动适配深/浅色
        static let background = Color(uiColor: .systemBackground)
        static let primaryText = Color(uiColor: .label)
        static let secondaryText = Color(uiColor: .secondaryLabel)
        
        static let accent = LinearGradient(
            colors: [Color(hex: "#6E64F0"), Color(hex: "#4388F5")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let primaryButtonBackground = Color.black
        static let primaryButtonText = Color.white
        
        static let destructiveText = Color.red
    }
    
    /// 字体集
    enum Fonts {
        static let largeTitle = Font.system(size: 34, weight: .bold)
        static let title2 = Font.system(size: 22, weight: .semibold)
        static let headline = Font.system(size: 17, weight: .semibold)
        static let body = Font.system(size: 17, weight: .regular)
    }
    
    /// 间距集
    enum Spacing {
        static let small: CGFloat = 8
        static let medium: CGFloat = 16
        static let large: CGFloat = 24
        static let xlarge: CGFloat = 32
    }
    
    /// 圆角集
    enum Radii {
        static let standard: CGFloat = 10
    }
}

/// 应用主题模式：跟随系统 / 浅色 / 深色
enum ThemeMode: String, CaseIterable, Identifiable, Hashable {
    case system
    case light
    case dark
    
    var id: String { rawValue }
    
    /// 映射到 SwiftUI 的 `ColorScheme?`
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
