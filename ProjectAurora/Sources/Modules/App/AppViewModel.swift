import Foundation
import Combine

/// `AppViewModel` 是整个应用程序的最高层级状态管理器。
///
/// 它负责决定应用程序的初始流程：是应该向用户展示引导页，
/// 还是直接进入主应用流程（由RootView管理）。
@MainActor
class AppViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    /// 向视图暴露是否应该显示引导页。
    /// 当这个值改变时（例如，用户完成了引导），视图会自动切换。
     @Published var shouldShowOnboarding: Bool
     
     /// 向视图暴露是否应该显示“What's New”页面。
     @Published var shouldShowWhatsNew: Bool

    // MARK: - Private Properties
    
    private let onboardingStatusService: OnboardingStatusService
    private let whatsNewService: WhatsNewService
    private let templatePreferenceService: TemplatePreferenceService
    private let analyticsService: AnalyticsService
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initializer
    
    init(
        onboardingStatusService: OnboardingStatusService,
        whatsNewService: WhatsNewService,
        templatePreferenceService: TemplatePreferenceService,
        analyticsService: AnalyticsService
    ) {
        self.onboardingStatusService = onboardingStatusService
        self.whatsNewService = whatsNewService
        self.templatePreferenceService = templatePreferenceService
        self.analyticsService = analyticsService
        
        // 初始化时，直接从服务中读取当前状态
        let hasCompletedOnboarding = onboardingStatusService.hasCompletedOnboarding
        self.shouldShowOnboarding = !hasCompletedOnboarding
        
        // 只有在完成引导页后，才需要判断是否显示What's New
        self.shouldShowWhatsNew = hasCompletedOnboarding && whatsNewService.shouldShowWhatsNew

        let hasTemplatePreference = templatePreferenceService.currentPreference != nil
        if hasCompletedOnboarding && !hasTemplatePreference {
            ensureDefaultTemplatePreference()
        }
        
        subscribeToOnboardingChanges()
        subscribeToTemplatePreferenceChanges()
    }
    
    // MARK: - Public Methods
    
    /// 当用户完成引导页时，调用此方法。
    func completeOnboarding() {
        onboardingStatusService.markAsCompleted()
        ensureDefaultTemplatePreference()
        
        // 完成引导后，重新检查是否需要显示What's New
        self.shouldShowWhatsNew = whatsNewService.shouldShowWhatsNew
    }
    
    /// 当用户关闭“What's New”页面时调用。
    func completeWhatsNew() {
        whatsNewService.markCurrentVersionAsSeen()
        self.shouldShowWhatsNew = false // 直接将状态设置为false，关闭视图
    }

    /// 储存模板偏好设置。
    func saveTemplatePreference(_ preference: UserTemplatePreference) {
        templatePreferenceService.save(preference)
        analyticsService.track(
            event: "template_selected",
            parameters: [
                "template": preference.selectedTemplate.rawValue,
                "variant": preference.selectedVariantID ?? "default"
            ]
        )
    }

    /// 清除模板偏好设置，可用于开发者重置入口。
    func resetTemplatePreference() {
        templatePreferenceService.clear()
        analyticsService.track(event: "template_reset", parameters: [:])
    }
    
    // MARK: - Private Methods
    
    /// 订阅引导页完成状态的变化。
    private func subscribeToOnboardingChanges() {
        onboardingStatusService.hasCompletedOnboardingPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] hasCompleted in
                guard let self = self else { return }
                self.shouldShowOnboarding = !hasCompleted
                if hasCompleted {
                    self.shouldShowWhatsNew = self.whatsNewService.shouldShowWhatsNew
                    self.ensureDefaultTemplatePreference()
                }
                print("🔄 AppViewModel: 引导页状态已更新 -> 应该显示: \(!hasCompleted)")
            }
            .store(in: &cancellables)
    }

    private func subscribeToTemplatePreferenceChanges() {
        templatePreferenceService.preferencePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] preference in
                guard let self = self else { return }
                let hasCompletedOnboarding = !self.shouldShowOnboarding
                if hasCompletedOnboarding && preference == nil {
                    self.ensureDefaultTemplatePreference()
                }
            }
            .store(in: &cancellables)
    }

    private func ensureDefaultTemplatePreference() {
        guard templatePreferenceService.currentPreference == nil else { return }
        let preference = AppExperience.defaultTemplatePreference()
        templatePreferenceService.save(preference)
    }
}
