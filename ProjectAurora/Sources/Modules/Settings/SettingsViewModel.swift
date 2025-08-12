import Foundation
import Combine

/// `SettingsViewModel` 负责设置页面的所有业务逻辑。
///
/// 它是一个典型的协调者，从多个服务（认证和支付）中获取数据，
/// 并将这些数据组合成可供视图直接使用的状态。
@MainActor
class SettingsViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    /// 当前用户的显示名称。
    @Published var userDisplayName: String = "未登录"
    
    /// 当前用户的邮箱。
    @Published var userEmail: String = ""
    
    /// 当前用户的订阅状态。
    @Published var subscriptionStatus: SubscriptionStatus = .notSubscribed
    
    // MARK: - Private Properties
    
    private let authService: AuthenticationService
    private let monetizationService: MonetizationService
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initializer
    
    init(
        authService: AuthenticationService,
        monetizationService: MonetizationService
    ) {
        self.authService = authService
        self.monetizationService = monetizationService
        
        // 订阅两个服务的数据流
        subscribeToAuthChanges()
        subscribeToMonetizationChanges()
    }
    
    // MARK: - Private Subscription Methods
    
    /// 订阅认证服务的用户状态变化。
    private func subscribeToAuthChanges() {
        authService.userPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] user in
                self?.userDisplayName = user?.displayName ?? "用户"
                self?.userEmail = user?.email ?? "无邮箱信息"
            }
            .store(in: &cancellables)
    }
    
    /// 订阅支付服务的订阅状态变化。
    private func subscribeToMonetizationChanges() {
        monetizationService.subscriptionStatusPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                self?.subscriptionStatus = status
            }
            .store(in: &cancellables)
    }
}
