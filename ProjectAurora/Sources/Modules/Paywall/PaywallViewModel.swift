import Foundation
import Combine

/// `PaywallViewModel` 负责付费墙页面的所有业务逻辑。
///
/// 它通过 `MonetizationService` 协议与支付后端交互，完全解耦。
/// 它向视图暴露了商品列表、加载状态和订阅状态，以便UI可以清晰地展示信息。
@MainActor
class PaywallViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    /// 向视图暴露可供购买的商品列表。
    @Published var products: [Product] = []
    
    /// 指示当前是否正在进行网络操作（如获取商品、购买）。
    /// 视图可以根据此状态显示加载指示器。
    @Published var isLoading: Bool = false
    
    /// 当前用户的订阅状态。
    @Published var subscriptionStatus: SubscriptionStatus = .notSubscribed
    
    /// 用户输入的序列号
    @Published var serialCode: String = ""
    
    /// 兑换错误提示
    @Published var redeemErrorMessage: String? = nil

    /// 当前选中的商品ID（默认选中年度套餐）
    @Published var selectedProductId: String? = nil

    /// 限时优惠相关
    @Published var offerEndsAt: Date = Date().addingTimeInterval(2 * 60 * 60) // 默认2小时
    @Published private var now: Date = Date()
    
    // MARK: - Private Properties
    
    private let monetizationService: MonetizationService
    private var cancellables = Set<AnyCancellable>()
    private var timerCancellable: AnyCancellable?
    
    // MARK: - Initializer
    
    init(monetizationService: MonetizationService) {
        self.monetizationService = monetizationService
        
        // 订阅来自支付服务的状态变化
        subscribeToStatusChanges()
        
        // 初始化时立即获取商品列表
        loadProducts()

        // 启动倒计时
        startOfferCountdown()
    }
    
    // MARK: - Public Methods
    
    /// 从支付服务获取商品列表。
    func loadProducts() {
        isLoading = true
    _Concurrency.Task {
            do {
                self.products = try await monetizationService.fetchProducts()
                // 默认选中年度套餐
                if let yearly = self.products.first(where: { $0.id.localizedCaseInsensitiveContains("year") }) {
                    self.selectedProductId = yearly.id
                } else {
                    self.selectedProductId = self.products.first?.id
                }
            } catch {
                print("❌ PaywallViewModel: 获取商品失败 - \(error.localizedDescription)")
                // 在这里可以添加错误处理逻辑，例如显示一个错误提示
            }
            isLoading = false
        }
    }
    
    /// 处理购买指定商品的逻辑。
    func purchase(product: Product) {
        isLoading = true
    _Concurrency.Task {
            do {
                try await monetizationService.purchase(product: product)
            } catch {
                print("❌ PaywallViewModel: 购买失败 - \(error.localizedDescription)")
            }
            isLoading = false
        }
    }
    
    /// 处理恢复购买的逻辑。
    func restorePurchases() {
        isLoading = true
    _Concurrency.Task {
            do {
                try await monetizationService.restorePurchases()
            } catch {
                print("❌ PaywallViewModel: 恢复购买失败 - \(error.localizedDescription)")
            }
            isLoading = false
        }
    }

    /// 使用序列号兑换会员
    func redeemSerialCode() {
        let code = serialCode
        guard !code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            redeemErrorMessage = "请输入序列号"
            return
        }
        redeemErrorMessage = nil
        isLoading = true
    _Concurrency.Task {
            do {
                try await monetizationService.redeem(serialCode: code)
                serialCode = ""
            } catch {
                redeemErrorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    /// 购买当前选中商品
    func purchaseSelected() {
        guard let selId = selectedProductId, let product = products.first(where: { $0.id == selId }) else { return }
        purchase(product: product)
    }

    /// 是否处于限时优惠期
    var isOfferActive: Bool { now < offerEndsAt }

    /// 剩余时间文本 HH:mm:ss
    var timeRemainingText: String {
        let remaining = max(0, Int(offerEndsAt.timeIntervalSince(now)))
        let h = remaining / 3600
        let m = (remaining % 3600) / 60
        let s = remaining % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }

    /// 折扣徽标（根据 product.id 简单映射，Mock 用）
    func discountBadge(for product: Product) -> String? {
        guard isOfferActive else { return nil }
        let id = product.id.lowercased()
        if id.contains("life") { return "最佳价值" }
        if id.contains("year") { return "最受欢迎" }
        if id.contains("month") { return "灵活选择" }
        return nil
    }

    private func startOfferCountdown() {
        timerCancellable?.cancel()
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] date in
                self?.now = date
            }
    }
    
    // MARK: - Private Methods
    
    /// 订阅 `monetizationService` 的 `subscriptionStatusPublisher` 来接收状态更新。
    private func subscribeToStatusChanges() {
        monetizationService.subscriptionStatusPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                self?.subscriptionStatus = status
                print("🔄 PaywallViewModel: 订阅状态已更新 -> \(status)")
            }
            .store(in: &cancellables)
    }
}
