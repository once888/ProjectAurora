import SwiftUI
import Combine
import CoreData

@MainActor
struct RootView: View {
    
    @StateObject var viewModel: RootViewModel
    
    // RootView现在持有所有需要的服务，以便创建子视图的ViewModel
    let authService: AuthenticationService
    let monetizationService: MonetizationService
    let templatePreferenceService: TemplatePreferenceService
    let templateRepository: TemplatePackRepository
    let analyticsService: AnalyticsService
    
    // 用于控制付费墙和设置页sheet是否显示的本地状态
    @State private var isShowingPaywall = false
    @State private var isShowingSettings = false
    @StateObject private var exploreViewModel = ExploreViewModel()
    @StateObject private var profileViewModel: ProfileViewModel
    @StateObject private var homeViewModel = HomeViewModel()
    @StateObject private var tasksViewModel = TasksViewModel()
    @State private var selectedTab: Tab = .home
    @State private var subscriptionStatus: SubscriptionStatus = .notSubscribed
    
    init(
        viewModel: RootViewModel,
        authService: AuthenticationService,
        monetizationService: MonetizationService,
        templatePreferenceService: TemplatePreferenceService,
        templateRepository: TemplatePackRepository,
        analyticsService: AnalyticsService
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.authService = authService
        self.monetizationService = monetizationService
        self.templatePreferenceService = templatePreferenceService
        self.templateRepository = templateRepository
        self.analyticsService = analyticsService
        _profileViewModel = StateObject(wrappedValue: ProfileViewModel(authService: authService, monetizationService: monetizationService))
    }
    
    var body: some View {
        tabContainer
            // 付费墙
            .sheet(isPresented: $isShowingPaywall) {
                let paywallViewModel = PaywallViewModel(monetizationService: monetizationService)
                let featureContext = PaywallFeatureContext(
                    templatePack: viewModel.activeTemplatePack,
                    fallbackTemplateType: viewModel.templatePreference?.selectedTemplate
                )
                PaywallView(viewModel: paywallViewModel, featureContext: featureContext)
#if os(iOS)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
#endif
            }
            // 设置
            .sheet(isPresented: $isShowingSettings) {
                let settingsViewModel = SettingsViewModel(
                    authService: authService,
                    monetizationService: monetizationService
                )
                SettingsView(viewModel: settingsViewModel)
            }
            .onAppear(perform: syncTemplateExperience)
            .onChange(of: viewModel.activeTemplatePack) { _ in
                syncTemplateExperience()
            }
            .onChange(of: viewModel.templatePreference) { _ in
                syncTemplateExperience()
            }
            .onReceive(monetizationService.subscriptionStatusPublisher.receive(on: DispatchQueue.main)) { status in
                subscriptionStatus = status
            }
    }
    
    // Tab 容器：始终展示底部导航，最后一个为“我的”并提供登录
    private var tabContainer: some View {
        TabView(selection: $selectedTab) {
            homeTab
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("首页")
                }
                .tag(Tab.home)
            exploreTab
                .tabItem {
                    Image(systemName: "sparkles")
                    Text("发现")
                }
                .tag(Tab.explore)
            profileTab
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("我的")
                }
                .tag(Tab.profile)
        }
    }
    
    // 首页 Tab：核心功能与升级入口
    private var homeTab: some View {
        NavigationStack {
            HomeView(
                viewModel: homeViewModel,
                tasksViewModel: tasksViewModel,
                pricingConfiguration: viewModel.templatePreference?.pricingConfiguration,
                subscriptionStatus: subscriptionStatus,
                onUpgrade: { isShowingPaywall = true }
            )
            .toolbar {
#if os(iOS) || os(tvOS)
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { isShowingPaywall = true }) {
                        Label("升级", systemImage: "star.fill")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    settingsToolbarButton
                }
#endif
#if os(macOS)
                ToolbarItem(placement: .automatic) {
                    Button(action: { isShowingPaywall = true }) {
                        Label("升级", systemImage: "star.fill")
                    }
                }
                ToolbarItem(placement: .automatic) {
                    settingsToolbarButton
                }
#endif
            }
            .navigationTitle("首页")
#if os(iOS) || os(tvOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
        }
    }
    
    // 发现 Tab：历史任务与番茄记录
    private var exploreTab: some View {
        NavigationStack {
            ExploreView(
                viewModel: exploreViewModel,
                tasksViewModel: tasksViewModel
            )
#if os(iOS) || os(tvOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
        }
    }
    
    // 我的 Tab：个性化仪表盘
    private var profileTab: some View {
        NavigationStack {
            ProfileView(
                viewModel: profileViewModel,
                onShowSettings: { isShowingSettings = true },
                onShowPaywall: { isShowingPaywall = true },
                onSwitchToHome: { selectedTab = .home },
                onSwitchToExplore: { selectedTab = .explore },
                onSignIn: { viewModel.signIn() },
                onSignOut: { viewModel.signOut() }
            )
        }
    }
}

private extension RootView {
    var settingsToolbarButton: some View {
        Button(action: { isShowingSettings = true }) {
            Image(systemName: "gearshape.fill")
                .font(Theme.Fonts.headline)
                .foregroundStyle(Theme.Colors.accent)
        }
    }
}

private extension RootView {
    enum Tab: Hashable {
        case home
        case explore
        case profile
    }
}

private extension RootView {
    func syncTemplateExperience() {
        homeViewModel.applyTemplateContext(
            templatePack: viewModel.activeTemplatePack,
            preference: viewModel.templatePreference
        )
        let pomodoroEnabled = viewModel.templatePreference?.isPomodoroEnabled ?? true
        tasksViewModel.updatePomodoroEnabled(pomodoroEnabled)
        homeViewModel.refresh(with: tasksViewModel.tasks)
    }

}

// MARK: - Preview
#Preview {
    let authService = MockAuthenticationService(isLoggedIn: true)
    let monetizationService = MockMonetizationService()
    let container = PersistenceController.inMemoryContainer()
    let templateRepository = StaticTemplatePackRepository()
    let analyticsService = ConsoleAnalyticsService()
    let preference = UserTemplatePreference(
        selectedTemplate: .todo,
        selectedVariantID: "todo.list",
        reminderTimeComponents: DateComponents(hour: 9, minute: 0),
        extraSettings: [:],
        createdAt: Date(),
        updatedAt: Date()
    )
    seedTemplatePreference(preference, in: container)

    let templatePreferenceRepository = CoreDataTemplatePreferenceRepository(container: container)
    let templatePreferenceService = CoreDataTemplatePreferenceService(repository: templatePreferenceRepository)
    let viewModel = RootViewModel(
        authService: authService,
        templatePreferenceService: templatePreferenceService,
        templateRepository: templateRepository
    )

    return RootView(
        viewModel: viewModel,
        authService: authService,
        monetizationService: monetizationService,
        templatePreferenceService: templatePreferenceService,
        templateRepository: templateRepository,
        analyticsService: analyticsService
    )
}

private func seedTemplatePreference(_ preference: UserTemplatePreference, in container: NSPersistentContainer) {
    let context = container.viewContext
    let entity = TemplatePreferenceEntity(context: context)
    entity.update(from: preference)
    try? context.save()
}
