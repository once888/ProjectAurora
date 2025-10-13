import SwiftUI

struct BrandThemeProfile: Identifiable, Hashable {
    let id: String
    let name: String
    let template: TemplateType
    let primaryHex: String
    let secondaryHex: String
    let gradientHexes: [String]
    let description: String

    var primaryColor: Color {
        Color(hex: primaryHex)
    }

    var secondaryColor: Color {
        Color(hex: secondaryHex)
    }

    var gradient: LinearGradient {
        let colors = gradientHexes.map { Color(hex: $0) }
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

struct BrandThemeProvider {
    static func defaultTheme(for template: TemplateType) -> BrandThemeProfile {
        switch template {
        case .todo:
            return BrandThemeProfile(
                id: "brand.todo.sunrise",
                name: "晨曦聚焦",
                template: .todo,
                primaryHex: "#6E64F0",
                secondaryHex: "#4388F5",
                gradientHexes: ["#6E64F0", "#4388F5"],
                description: "高能效率感的紫蓝渐变。"
            )
        case .finance:
            return BrandThemeProfile(
                id: "brand.finance.emerald",
                name: "翡翠盈余",
                template: .finance,
                primaryHex: "#2ECC71",
                secondaryHex: "#27AE60",
                gradientHexes: ["#52E3C2", "#0FB67B"],
                description: "专业可信的绿色财务色盘。"
            )
        case .journal:
            return BrandThemeProfile(
                id: "brand.journal.midnight",
                name: "午夜沉思",
                template: .journal,
                primaryHex: "#A18CD1",
                secondaryHex: "#FBC2EB",
                gradientHexes: ["#A18CD1", "#FBC2EB"],
                description: "柔和静谧的暮色渐变。"
            )
        }
    }

    static func recommendedThemes(for template: TemplateType) -> [BrandThemeProfile] {
        switch template {
        case .todo:
            return [
                defaultTheme(for: .todo),
                BrandThemeProfile(
                    id: "brand.todo.neon",
                    name: "霓虹加速",
                    template: .todo,
                    primaryHex: "#FF7E5F",
                    secondaryHex: "#FEB47B",
                    gradientHexes: ["#FF7E5F", "#FEB47B"],
                    description: "高亮暖色调，适合激励型 ToDo。"
                ),
                BrandThemeProfile(
                    id: "brand.todo.ocean",
                    name: "海蓝专注",
                    template: .todo,
                    primaryHex: "#43C6AC",
                    secondaryHex: "#191654",
                    gradientHexes: ["#43C6AC", "#191654"],
                    description: "冷静的海洋色，适合深度工作场景。"
                )
            ]
        case .finance:
            return [
                defaultTheme(for: .finance),
                BrandThemeProfile(
                    id: "brand.finance.sapphire",
                    name: "蓝宝稳健",
                    template: .finance,
                    primaryHex: "#396AFB",
                    secondaryHex: "#2948FF",
                    gradientHexes: ["#396AFB", "#2948FF"],
                    description: "商务蓝，适合记账与报表。"
                ),
                BrandThemeProfile(
                    id: "brand.finance.charcoal",
                    name: "石墨专业",
                    template: .finance,
                    primaryHex: "#232526",
                    secondaryHex: "#414345",
                    gradientHexes: ["#232526", "#414345"],
                    description: "偏灰黑的专业金融风格。"
                )
            ]
        case .journal:
            return [
                defaultTheme(for: .journal),
                BrandThemeProfile(
                    id: "brand.journal.dawn",
                    name: "拂晓柔光",
                    template: .journal,
                    primaryHex: "#FAD0C4",
                    secondaryHex: "#FFD1FF",
                    gradientHexes: ["#FAD0C4", "#FFD1FF"],
                    description: "柔粉色调，适合情绪记录。"
                ),
                BrandThemeProfile(
                    id: "brand.journal.dusk",
                    name: "薄暮冥想",
                    template: .journal,
                    primaryHex: "#5B5F97",
                    secondaryHex: "#FFC8DD",
                    gradientHexes: ["#5B5F97", "#FFC8DD"],
                    description: "淡紫色调，营造温柔夜晚氛围。"
                ),
                BrandThemeProfile(
                    id: "brand.journal.forest",
                    name: "森语心境",
                    template: .journal,
                    primaryHex: "#5A3F37",
                    secondaryHex: "#2C7744",
                    gradientHexes: ["#5A3F37", "#2C7744"],
                    description: "大地绿色，强调疗愈与自然。"
                )
            ]
        }
    }
}
