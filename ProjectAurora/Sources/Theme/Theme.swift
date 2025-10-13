import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// `Theme` 是 Project Aurora 的视觉识别引擎。
///
/// 它定义了应用程序中所有UI元素的样式，包括颜色、字体、间距和圆角。
/// 通过集中管理这些样式，我们可以轻松地在整个应用中保持视觉一致性，
/// 并且未来可以实现一键切换不同的主题（例如，暗夜模式、科技蓝主题等）。
enum Theme {
    
    /// 颜色集
    enum Colors {
        // 使用系统语义颜色以便自动适配深/浅色
        #if canImport(UIKit)
        static let background = Color(uiColor: .systemBackground)
        static let primaryText = Color(uiColor: .label)
        static let secondaryText = Color(uiColor: .secondaryLabel)
        static let surface = Color(uiColor: .secondarySystemBackground)
        static let elevatedSurface = Color(uiColor: .tertiarySystemBackground)
        #elseif canImport(AppKit)
        static let background = Color(nsColor: .windowBackgroundColor)
        static let primaryText = Color(nsColor: .labelColor)
        static let secondaryText = Color(nsColor: .secondaryLabelColor)
        static let surface = Color(nsColor: .underPageBackgroundColor)
        static let elevatedSurface = Color(nsColor: .controlBackgroundColor)
        #else
        static let background = Color.white
        static let primaryText = Color.black
        static let secondaryText = Color.gray
        static let surface = Color(white: 0.95)
        static let elevatedSurface = Color(white: 0.9)
        #endif
        
        static let accent = LinearGradient(
            colors: [Color(hex: "#6E64F0"), Color(hex: "#4388F5")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        static let accentColor = Color(hex: "#5D6CF2")
        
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
        static let callout = Font.system(size: 15, weight: .medium)
    }
    
    /// 间距集
    enum Spacing {
        static let small: CGFloat = 8
        static let medium: CGFloat = 16
        static let large: CGFloat = 24
        static let xlarge: CGFloat = 32
        static let xxlarge: CGFloat = 48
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
