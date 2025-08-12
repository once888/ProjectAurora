import SwiftUI

@main
struct ProjectAuroraApp: App {
    
    // MARK: - App-Level State Objects and Services
    
    /// App的顶层ViewModel，管理引导流程。
    @StateObject private var appViewModel: AppViewModel
    
    // 在App顶层创建并持有所有需要的服务实例。
    // 这些服务将在整个App的生命周期内存在。
    private let authService: AuthenticationService
    private let monetizationService: MonetizationService
    private let onboardingStatusService: OnboardingStatusService
    
    // MARK: - Initializer
    
    init() {
        // 1. 创建所有需要的服务实例
        let onboardingService = UserDefaultsOnboardingStatusService()
        let authService = MockAuthenticationService(isLoggedIn: false)
        let monetizationService = MockMonetizationService()
        
        // 2. 将服务实例保存到属性中
        self.onboardingStatusService = onboardingService
        self.authService = authService
        self.monetizationService = monetizationService
        
        // 3. 创建顶层ViewModel并注入其需要的服务
        _appViewModel = StateObject(wrappedValue: AppViewModel(onboardingStatusService: onboardingService))
    }
    
    // MARK: - Body
    
    var body: some Scene {
        WindowGroup {
            // 4. 将顶层ViewModel和所有服务实例传递给AppView
            AppView(
                viewModel: appViewModel,
                authService: authService,
                monetizationService: monetizationService
            )
        }
    }
}
