import SwiftUI
import Foundation

/// `PaywallView` 是向用户展示订阅选项的界面。
///
/// 这个视图完全由 `PaywallViewModel` 驱动，并使用 `Theme` 引擎进行样式化。
/// 它负责展示产品、处理加载状态，并在用户已经订阅时显示感谢信息。
struct PaywallView: View {

    /// 从外部注入的 ViewModel。使用 `@StateObject` 来管理其生命周期。
    @StateObject private var viewModel: PaywallViewModel

    /// 当前付费墙所针对的模板上下文，驱动文案展示。
    private let featureContext: PaywallFeatureContext

    /// 用于关闭视图的环境变量。
    @Environment(\.dismiss) var dismiss

    init(viewModel: PaywallViewModel, featureContext: PaywallFeatureContext = .generic) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.featureContext = featureContext
    }

    var body: some View {
        NavigationView {
            ZStack {
                // 背景色
                Theme.Colors.background.edgesIgnoringSafeArea(.all)
                
                // 根据订阅状态显示不同内容
                if viewModel.subscriptionStatus.isActive {
                    alreadySubscribedView
                } else {
                    mainPaywallContent
                }
                
                // 如果正在加载，显示一个覆盖整个屏幕的加载指示器
                if viewModel.isLoading {
                    loadingOverlay
                }
            }
            .navigationTitle(featureContext.navigationTitle)
#if os(iOS) || os(tvOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .toolbar {
                // 关闭按钮
#if os(iOS) || os(tvOS)
                ToolbarItem(placement: .navigationBarLeading) {
                    closeToolbarButton
                }
#endif
#if os(macOS)
                ToolbarItem(placement: .automatic) {
                    closeToolbarButton
                }
#endif
            }
        }
    }
    
    /// 付费墙的主要内容视图（重设为对比式付费墙）
    private var mainPaywallContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: Theme.Spacing.medium) {
                headerView
                    .padding(.top, Theme.Spacing.large)

                if viewModel.isOfferActive { countdownBanner }

                planSelectionView

                primaryCTA
                    .padding(.top, Theme.Spacing.small)

                if !featureContext.highlights.isEmpty {
                    featureHighlightsSection
                        .padding(.top, Theme.Spacing.medium)
                }

                serialRedeemSection
                    .padding(.top, Theme.Spacing.small)

                footerButtons
                    .padding(.top, Theme.Spacing.large)
            }
            .padding(.horizontal, Theme.Spacing.medium)
            .padding(.bottom, Theme.Spacing.xlarge)
        }
    }
    
    /// 顶部标题与卖点
    private var headerView: some View {
        VStack(spacing: Theme.Spacing.small) {
            Image(systemName: featureContext.heroSymbolName)
                .font(.system(size: 44))
                .foregroundStyle(Theme.Colors.accent)
            Text(featureContext.heroTitle)
                .font(Theme.Fonts.largeTitle)
                .foregroundColor(Theme.Colors.primaryText)
            Text(featureContext.heroSubtitle)
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.secondaryText)
        }
    }

    /// 限时优惠倒计时
    private var countdownBanner: some View {
        HStack {
            Image(systemName: "clock.fill")
            Text("限时优惠结束于")
            Text(viewModel.timeRemainingText)
                .fontWeight(.semibold)
        }
        .font(Theme.Fonts.body)
        .foregroundColor(Theme.Colors.primaryButtonText)
        .padding(Theme.Spacing.small)
        .frame(maxWidth: .infinity)
        .background(Theme.Colors.accent)
        .cornerRadius(Theme.Radii.standard)
    }

    /// 方案选择（卡片对比）
    private var planSelectionView: some View {
        VStack(spacing: Theme.Spacing.small) {
            ForEach(viewModel.products, id: \.id) { product in
                PlanCard(
                    product: product,
                    selected: viewModel.selectedProductId == product.id,
                    badge: viewModel.discountBadge(for: product)
                ) {
                    viewModel.selectedProductId = product.id
                }
            }
        }
    }

    /// 主按钮
    private var primaryCTA: some View {
        Button(action: { viewModel.purchaseSelected() }) {
            HStack {
                Image(systemName: "lock.open.fill")
                Text(featureContext.ctaTitle)
            }
            .font(Theme.Fonts.headline)
            .foregroundColor(Theme.Colors.primaryButtonText)
            .padding(Theme.Spacing.medium)
            .frame(maxWidth: .infinity)
            .background(Theme.Colors.accent)
            .cornerRadius(Theme.Radii.standard)
        }
        .disabled(viewModel.products.isEmpty)
    }

    /// 高级功能亮点
    private var featureHighlightsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.small) {
            Text(featureContext.highlightsTitle)
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.primaryText)

            VStack(spacing: Theme.Spacing.medium) {
                ForEach(featureContext.highlights) { highlight in
                    FeatureRow(
                        icon: highlight.icon,
                        title: highlight.title,
                        subtitle: highlight.subtitle
                    )
                }
            }
            .padding(.top, Theme.Spacing.small)
        }
    }

    /// 序列号兑换（可折叠）
    private var serialRedeemSection: some View {
        DisclosureGroup("已有序列号？点击兑换") {
            VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                HStack {
                    TextField(featureContext.redeemPlaceholder, text: $viewModel.serialCode)
                        .textFieldStyle(.roundedBorder)
#if os(iOS)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
#endif
                    Button("兑换") { viewModel.redeemSerialCode() }
                        .buttonStyle(.borderedProminent)
                }
                if let msg = viewModel.redeemErrorMessage {
                    Text(msg)
                        .font(.footnote)
                        .foregroundColor(Theme.Colors.destructiveText)
                }
            }
            .padding(.top, Theme.Spacing.small)
        }
        .font(Theme.Fonts.body)
    }
    
    /// 商品选项列表
    private var productSelectionView: some View {
        VStack(spacing: Theme.Spacing.small) {
            ForEach(viewModel.products) { product in
                Button(action: {
                    viewModel.purchase(product: product)
                }) {
                    ProductRow(product: product)
                }
            }
        }
    }
    
    /// 已经订阅后显示的视图
    private var alreadySubscribedView: some View {
        VStack(spacing: Theme.Spacing.medium) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 60))
                .foregroundStyle(Theme.Colors.accent)
            Text("您已解锁 \(featureContext.featureName) 高级功能")
                .font(Theme.Fonts.title2)
            if case .subscribed(let planName) = viewModel.subscriptionStatus {
                Text("当前方案: \(planName)")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
        }
    }
    
    /// 加载遮罩层
    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.4).edgesIgnoringSafeArea(.all)
            ProgressView("处理中...")
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                .padding(Theme.Spacing.large)
                .background(Color.black.opacity(0.7))
                .foregroundColor(.white)
                .cornerRadius(Theme.Radii.standard)
        }
    }
    
    /// 底部按钮（恢复购买、条款）
    private var footerButtons: some View {
        HStack {
            Button("恢复购买") {
                viewModel.restorePurchases()
            }
            Spacer()
            Button("服务条款") { /* TODO: 打开服务条款链接 */ }
            Spacer()
            Button("隐私政策") { /* TODO: 打开隐私政策链接 */ }
        }
        .font(.footnote)
        .foregroundColor(Theme.Colors.secondaryText)
        .padding(.vertical, Theme.Spacing.small)
    }
}

private extension PaywallView {
    var closeToolbarButton: some View {
        Button("关闭") {
            dismiss()
        }
        .tint(Color(Theme.Colors.primaryText))
    }
}

// MARK: - Subviews

/// 用于显示单条特性的辅助视图
struct FeatureRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.medium) {
            Image(systemName: icon)
                .font(.headline)
                .frame(width: 28)
                .foregroundStyle(Theme.Colors.accent)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.primaryText)
                Text(subtitle)
                    .font(.footnote)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
        }
    }
}

/// 用于显示单个商品选项的辅助视图
struct ProductRow: View {
    let product: Product
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(product.displayName)
                    .font(Theme.Fonts.headline)
                Text(product.description)
                    .font(.subheadline)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
            Spacer()
            Text(product.priceString)
                .font(Theme.Fonts.headline)
        }
        .padding(Theme.Spacing.medium)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(Theme.Radii.standard)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radii.standard)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
        .foregroundColor(Theme.Colors.primaryText)
    }
}

// MARK: - Feature Context

struct PaywallFeatureContext {
    struct Highlight: Identifiable {
        let id = UUID()
        let icon: String
        let title: String
        let subtitle: String
    }

    let featureName: String
    let heroTitle: String
    let heroSubtitle: String
    let heroSymbolName: String
    let ctaTitle: String
    let highlightsTitle: String
    let highlights: [Highlight]
    let navigationTitle: String
    let redeemPlaceholder: String

    static let generic = PaywallFeatureContext(
        featureName: "Dev Diary Pro",
        heroTitle: "解锁 Dev Diary Pro",
        heroSubtitle: "把日常记录，变成可复用的知识资产",
        heroSymbolName: "sparkles",
        ctaTitle: "立即解锁 Pro",
        highlightsTitle: "Pro 版亮点",
        highlights: [
            Highlight(icon: "wand.and.stars", title: "AI 日志助手", subtitle: "一键生成总结与行动项，快速产出周报/日报内容"),
            Highlight(icon: "lock.shield", title: "本地加密仓", subtitle: "所有日记离线保存，支持 Face ID / Touch ID 私密解锁"),
            Highlight(icon: "waveform.path.ecg", title: "情绪 & 主题雷达", subtitle: "自动分析情绪、标签与高频主题，洞察效率波动")
        ],
        navigationTitle: "解锁 Dev Diary Pro",
        redeemPlaceholder: "例如：DEV-YEAR-XXXX"
    )
}

extension PaywallFeatureContext {
    init(templatePack: TemplatePack?, fallbackTemplateType: TemplateType? = nil) {
        if let pack = templatePack {
            self = PaywallFeatureContext.make(from: pack)
        } else if let type = fallbackTemplateType {
            self = PaywallFeatureContext.make(from: type)
        } else {
            self = .generic
        }
    }

    private static func make(from pack: TemplatePack) -> PaywallFeatureContext {
        let featureName = pack.type.paywallFeatureName
        let heroTitle = "解锁 \(featureName) 高级功能"
        let heroSubtitle = pack.type.marketingSubtitle
        let heroSymbol = pack.insightCards.first?.systemImageName ?? "sparkles"

        let mappedHighlights = pack.insightCards.map {
            Highlight(icon: $0.systemImageName, title: $0.title, subtitle: $0.subtitle)
        }

        let preferredHighlights: [Highlight]
        if mappedHighlights.isEmpty {
            preferredHighlights = pack.type.defaultPaywallHighlightSeeds.map {
                Highlight(icon: $0.icon, title: $0.title, subtitle: $0.subtitle)
            }
        } else {
            preferredHighlights = mappedHighlights
        }

        return PaywallFeatureContext(
            featureName: featureName,
            heroTitle: heroTitle,
            heroSubtitle: heroSubtitle,
            heroSymbolName: heroSymbol,
            ctaTitle: "立即解锁 \(featureName)",
            highlightsTitle: "\(featureName) 高级亮点",
            highlights: Array(preferredHighlights.prefix(3)),
            navigationTitle: heroTitle,
            redeemPlaceholder: "例如：AUR-YEAR-XXXX"
        )
    }

    private static func make(from type: TemplateType) -> PaywallFeatureContext {
        let featureName = type.paywallFeatureName
        let heroTitle = "解锁 \(featureName) 高级功能"
        let heroSubtitle = type.marketingSubtitle
        let seeds = type.defaultPaywallHighlightSeeds
        let highlights = seeds.map { Highlight(icon: $0.icon, title: $0.title, subtitle: $0.subtitle) }

        return PaywallFeatureContext(
            featureName: featureName,
            heroTitle: heroTitle,
            heroSubtitle: heroSubtitle,
            heroSymbolName: seeds.first?.icon ?? "sparkles",
            ctaTitle: "立即解锁 \(featureName)",
            highlightsTitle: "\(featureName) 高级亮点",
            highlights: Array(highlights.prefix(3)),
            navigationTitle: heroTitle,
            redeemPlaceholder: "例如：AUR-YEAR-XXXX"
        )
    }
}

// MARK: - Plan Card
private struct PlanCard: View {
    let product: Product
    let selected: Bool
    let badge: String?
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .center, spacing: Theme.Spacing.medium) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(displayTitle)
                            .font(Theme.Fonts.headline)
                        if let badge = badge {
                            Text(badge)
                                .font(.caption)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.orange.opacity(0.15))
                                .foregroundColor(.orange)
                                .cornerRadius(6)
                        }
                    }
                    Text(displaySubtitle)
                        .font(.subheadline)
                        .foregroundColor(Theme.Colors.secondaryText)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text(displayPrice)
                        .font(Theme.Fonts.headline)
                    if let per = perText {
                        Text(per)
                            .font(.footnote)
                            .foregroundColor(Theme.Colors.secondaryText)
                    }
                }
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Theme.Colors.accent)
                } else {
                    Image(systemName: "circle")
                        .foregroundStyle(Theme.Colors.secondaryText)
                }
            }
            .padding(Theme.Spacing.medium)
            .background(
                Group {
                    if selected {
                        Theme.Colors.accent.opacity(0.1)
                    } else {
                        Color.gray.opacity(0.08)
                    }
                }
            )
            .overlay(
                Group { 
                    if selected {
                        RoundedRectangle(cornerRadius: Theme.Radii.standard)
                            .stroke(Theme.Colors.accent, lineWidth: 1)
                    } else {
                        RoundedRectangle(cornerRadius: Theme.Radii.standard)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    }
                }
            )
            .cornerRadius(Theme.Radii.standard)
            .foregroundColor(Theme.Colors.primaryText)
        }
    }

    private var displayTitle: String {
        switch product.id.lowercased() {
        case let id where id.contains("month"): return "月度会员"
        case let id where id.contains("year"): return "年度会员"
        case let id where id.contains("life"): return "永久会员"
        default: return product.displayName
        }
    }

    private var displaySubtitle: String {
        switch product.id.lowercased() {
        case let id where id.contains("month"): return "按月灵活，随时取消"
        case let id where id.contains("year"): return "最受欢迎，年省更多"
        case let id where id.contains("life"): return "一次购买，永久解锁"
        default: return product.description
        }
    }

    private var displayPrice: String { product.priceString }
    private var perText: String? {
        let id = product.id.lowercased()
        if id.contains("month") { return "每月" }
        if id.contains("year") { return "每年" }
        if id.contains("life") { return nil }
        return nil
    }
}


// MARK: - Preview
#Preview {
    // 创建一个模拟服务和ViewModel用于预览
    let mockService = MockMonetizationService()
    let viewModel = PaywallViewModel(monetizationService: mockService)
    
    return PaywallView(viewModel: viewModel)
}
