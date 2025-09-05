import Foundation
import Combine

// MARK: - Data Models

/// 表示一个可供购买的商品（例如，一个订阅套餐）。
struct Product: Identifiable, Equatable {
    let id: String
    let displayName: String
    let description: String
    let priceString: String
}

/// 表示用户的订阅状态。
enum SubscriptionStatus: Equatable {
    case notSubscribed
    case subscribed(planName: String)
    case inTrial(planName: String, expiryDate: Date)
    
    var isActive: Bool {
        switch self {
        case .notSubscribed:
            return false
        case .subscribed, .inTrial:
            return true
        }
    }
}


// MARK: - Monetization Service Protocol

/// 定义了应用内购买服务必须遵守的合同。
///
/// 这个协议抽象了所有与支付相关的功能，使得我们可以轻松地在
/// StoreKit2、RevenueCat 或其他第三方支付服务之间切换，
/// 而无需修改任何业务逻辑代码。
protocol MonetizationService {
    
    /// 一个发布者，当用户的订阅状态发生变化时（例如，购买成功、订阅过期），
    /// 它会发出新的 `SubscriptionStatus`。
    var subscriptionStatusPublisher: AnyPublisher<SubscriptionStatus, Never> { get }
    
    /// 异步获取所有可供销售的商品列表。
    /// - Throws: 如果从服务器或 App Store 获取商品失败，则抛出错误。
    /// - Returns: 一个包含 `Product` 对象的数组。
    func fetchProducts() async throws -> [Product]
    
    /// 异步购买一个指定的商品。
    /// - Parameter product: 用户希望购买的 `Product` 对象。
    /// - Throws: 如果购买流程失败（例如，用户取消、支付失败），则抛出错误。
    func purchase(product: Product) async throws
    
    /// 异步恢复用户之前的所有购买记录。
    /// 这对于用户更换设备或重新安装应用至关重要。
    /// - Throws: 如果恢复购买失败，则抛出错误。
    func restorePurchases() async throws

    /// 使用序列号激活会员（例如：月度、年度、永久）。
    /// - Parameter serialCode: 序列号字符串（例如：`AUR-YEAR-XXXX`）。
    func redeem(serialCode: String) async throws
}
