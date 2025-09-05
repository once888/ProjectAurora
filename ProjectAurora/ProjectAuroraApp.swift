import SwiftUI
import Firebase // 确保在这里导入Firebase

@main
struct ProjectAuroraApp: App {
    
    @StateObject private var appViewModel: AppViewModel
    @AppStorage("themeMode") private var themeModeRaw: String = ThemeMode.system.rawValue
    private var themeMode: ThemeMode { ThemeMode(rawValue: themeModeRaw) ?? .system }
    
    private let authService: AuthenticationService
    private let monetizationService: MonetizationService
    private let onboardingStatusService: OnboardingStatusService
    private let whatsNewService: WhatsNewService
    
    init() {
        // **修复：将Firebase配置移到首行**
        // 必须先配置FirebaseApp，然后才能创建任何依赖它的服务。
        FirebaseApp.configure()
        
        // 现在可以安全地创建我们的服务了
        let authService = FirebaseAuthenticationService()
        let onboardingService = UserDefaultsOnboardingStatusService()
        let monetizationService = MockMonetizationService()
        let whatsNewService = UserDefaultsWhatsNewService()
        
        // 将服务实例保存到属性中
        self.onboardingStatusService = onboardingService
        self.authService = authService
        self.monetizationService = monetizationService
        self.whatsNewService = whatsNewService
        
        // 创建顶层ViewModel并注入其需要的所有服务
        _appViewModel = StateObject(wrappedValue: AppViewModel(
            onboardingStatusService: onboardingService,
            whatsNewService: whatsNewService
        ))
    }
    
    var body: some Scene {
        WindowGroup {
            AppView(
                viewModel: appViewModel,
                authService: authService,
                monetizationService: monetizationService
            )
            .preferredColorScheme(themeMode.colorScheme)
        }
    }
}
