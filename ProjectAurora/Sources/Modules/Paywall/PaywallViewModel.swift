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
    
    // MARK: - Private Properties
    
    private let monetizationService: MonetizationService
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initializer
    
    init(monetizationService: MonetizationService) {
        self.monetizationService = monetizationService
        
        // 订阅来自支付服务的状态变化
        subscribeToStatusChanges()
        
        // 初始化时立即获取商品列表
        loadProducts()
    }
    
    // MARK: - Public Methods
    
    /// 从支付服务获取商品列表。
    func loadProducts() {
        isLoading = true
        Task {
            do {
                self.products = try await monetizationService.fetchProducts()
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
        Task {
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
        Task {
            do {
                try await monetizationService.restorePurchases()
            } catch {
                print("❌ PaywallViewModel: 恢复购买失败 - \(error.localizedDescription)")
            }
            isLoading = false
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
