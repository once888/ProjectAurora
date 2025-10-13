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
    private let templatePreferenceService: TemplatePreferenceService
    private let templateRepository: TemplatePackRepository
    private let analyticsService: AnalyticsService
    
    init() {
        // **修复：将Firebase配置移到首行**
        // 必须先配置FirebaseApp，然后才能创建任何依赖它的服务。
        FirebaseApp.configure()
        
        // 现在可以安全地创建我们的服务了
        let authService = FirebaseAuthenticationService()
        let onboardingService = UserDefaultsOnboardingStatusService()
        let monetizationService = MockMonetizationService()
        let whatsNewService = UserDefaultsWhatsNewService()
        let persistenceContainer = PersistenceController.shared
        let templatePreferenceService = CoreDataTemplatePreferenceService(repository: CoreDataTemplatePreferenceRepository(container: persistenceContainer))
        let templateRepository = StaticTemplatePackRepository()
        let analyticsService = ConsoleAnalyticsService()
        
        // 将服务实例保存到属性中
        self.onboardingStatusService = onboardingService
        self.authService = authService
        self.monetizationService = monetizationService
        self.whatsNewService = whatsNewService
        self.templatePreferenceService = templatePreferenceService
        self.templateRepository = templateRepository
        self.analyticsService = analyticsService
        
        // 创建顶层ViewModel并注入其需要的所有服务
        _appViewModel = StateObject(wrappedValue: AppViewModel(
            onboardingStatusService: onboardingService,
            whatsNewService: whatsNewService,
            templatePreferenceService: templatePreferenceService,
            analyticsService: analyticsService
        ))
    }
    
    var body: some Scene {
        WindowGroup {
            AppView(
                viewModel: appViewModel,
                authService: authService,
                monetizationService: monetizationService,
                templateRepository: templateRepository,
                templatePreferenceService: templatePreferenceService,
                analyticsService: analyticsService
            )
            .preferredColorScheme(themeMode.colorScheme)
        }
    }
}
