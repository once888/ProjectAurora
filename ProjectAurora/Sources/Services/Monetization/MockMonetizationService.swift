import Foundation
import Combine

/// 一个用于测试和UI开发的`MonetizationService`模拟实现。
///
/// 这个类允许我们在没有连接到App Store的情况下，完整地测试付费墙的UI和业务逻辑。
/// 它模拟了获取商品、购买和恢复购买的流程。
class MockMonetizationService: MonetizationService, ObservableObject {
    
    // MARK: - Published Properties
    
    /// 使用@Published来发布当前的订阅状态，以便UI可以响应变化。
    @Published private var status: SubscriptionStatus
    
    /// 实现协议要求，将内部的@Published属性转换为一个标准的`AnyPublisher`。
    var subscriptionStatusPublisher: AnyPublisher<SubscriptionStatus, Never> {
        $status.eraseToAnyPublisher()
    }
    
    // MARK: - Initializer
    
    init(initialStatus: SubscriptionStatus = .notSubscribed) {
        self.status = initialStatus
        print("🤖 MockMonetization: 服务已初始化，初始状态为 \(initialStatus)")
    }
    
    // MARK: - Protocol Methods
    
    func fetchProducts() async throws -> [Product] {
        print("🤖 MockMonetization: 正在模拟获取商品列表...")
    try await _Concurrency.Task.sleep(nanoseconds: 1_500_000_000) // 模拟1.5秒网络延迟
        
        // 返回一个硬编码的、用于测试的商品列表
        let products = [
            Product(id: "pro_monthly", displayName: "月度会员", description: "按月解锁所有高级功能。", priceString: "¥18/月"),
            Product(id: "pro_yearly", displayName: "年度会员", description: "立省30%！畅享整年高级功能。", priceString: "¥148/年"),
            Product(id: "pro_lifetime", displayName: "永久会员", description: "一次购买，永久使用所有功能。", priceString: "¥298")
        ]
        
        print("🤖 MockMonetization: 成功获取到 \(products.count) 个商品。")
        return products
    }
    
    func purchase(product: Product) async throws {
        print("🤖 MockMonetization: 正在模拟购买商品 '\(product.displayName)'...")
    try await _Concurrency.Task.sleep(nanoseconds: 2_000_000_000) // 模拟2秒购买处理延迟
        
        // 模拟购买成功，并将状态更新为已订阅
        self.status = .subscribed(planName: product.displayName)
        print("✅ MockMonetization: 购买成功！当前订阅: \(product.displayName)。")
    }
    
    func restorePurchases() async throws {
        print("🤖 MockMonetization: 正在模拟恢复购买...")
    try await _Concurrency.Task.sleep(nanoseconds: 2_000_000_000) // 模拟2秒恢复处理延迟
        
        // 检查当前用户是否已经订阅，如果不是，则模拟恢复成功
        if !status.isActive {
            self.status = .subscribed(planName: "年度会员 (已恢复)")
            print("✅ MockMonetization: 恢复购买成功！")
        } else {
            print("ℹ️ MockMonetization: 用户已有有效订阅，无需恢复。")
        }
    }

    // MARK: - Serial Code Redeem
    func redeem(serialCode: String) async throws {
        print("🤖 MockMonetization: 正在模拟校验序列号 \(serialCode)...")
    try await _Concurrency.Task.sleep(nanoseconds: 1_000_000_000)
        let normalized = serialCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if normalized.hasPrefix("AUR-LIFE-") || normalized.hasPrefix("AUR-LIFETIME-") {
            self.status = .subscribed(planName: "永久会员 (序列号)")
            print("✅ MockMonetization: 序列号激活——永久会员")
        } else if normalized.hasPrefix("AUR-YEAR-") || normalized.hasPrefix("AUR-ANNUAL-") {
            self.status = .subscribed(planName: "年度会员 (序列号)")
            print("✅ MockMonetization: 序列号激活——年度会员")
        } else if normalized.hasPrefix("AUR-MONTH-") || normalized.hasPrefix("AUR-MONTHLY-") {
            self.status = .subscribed(planName: "月度会员 (序列号)")
            print("✅ MockMonetization: 序列号激活——月度会员")
        } else {
            throw NSError(domain: "MockMonetizationService", code: 400, userInfo: [NSLocalizedDescriptionKey: "无效的序列号"])
        }
    }
}
