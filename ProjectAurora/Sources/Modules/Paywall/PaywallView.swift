import SwiftUI

/// `PaywallView` 是向用户展示订阅选项的界面。
///
/// 这个视图完全由 `PaywallViewModel` 驱动，并使用 `Theme` 引擎进行样式化。
/// 它负责展示产品、处理加载状态，并在用户已经订阅时显示感谢信息。
struct PaywallView: View {
    
    /// 从外部注入的 ViewModel。使用 `@StateObject` 来管理其生命周期。
    @StateObject var viewModel: PaywallViewModel
    
    /// 用于关闭视图的环境变量。
    @Environment(\.dismiss) var dismiss
    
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
            .navigationTitle("解锁高级功能")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // 关闭按钮
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("关闭") {
                        dismiss()
                    }
                    .tint(Color(Theme.Colors.primaryText))
                }
            }
        }
    }
    
    /// 付费墙的主要内容视图
    private var mainPaywallContent: some View {
        VStack(spacing: Theme.Spacing.medium) {
            // 特性列表
            featureListView
                .padding(.top, Theme.Spacing.large)
            
            // 商品选项
            productSelectionView
            
            Spacer()
            
            // 恢复购买和法律信息
            footerButtons
        }
        .padding(.horizontal, Theme.Spacing.medium)
    }
    
    /// 特性列表
    private var featureListView: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            FeatureRow(icon: "sparkles", text: "无限次AI调用")
            FeatureRow(icon: "icloud.and.arrow.up.fill", text: "跨设备云同步")
            FeatureRow(icon: "lock.open.fill", text: "解锁所有高级模板")
        }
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
            Text("您已是高级会员")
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

// MARK: - Subviews

/// 用于显示单条特性的辅助视图
struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: Theme.Spacing.medium) {
            Image(systemName: icon)
                .font(.headline)
                .frame(width: 25)
                .foregroundStyle(Theme.Colors.accent)
            Text(text)
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.primaryText)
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


// MARK: - Preview
#Preview {
    // 创建一个模拟服务和ViewModel用于预览
    let mockService = MockMonetizationService()
    let viewModel = PaywallViewModel(monetizationService: mockService)
    
    return PaywallView(viewModel: viewModel)
}
