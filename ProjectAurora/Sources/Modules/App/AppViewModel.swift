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
    /// 向视图暴露是否应该显示引导页。
     @Published var shouldShowOnboarding: Bool
     
     /// 向视图暴露是否应该显示“What's New”页面。
     @Published var shouldShowWhatsNew: Bool
    // MARK: - Private Properties
    
    private let onboardingStatusService: OnboardingStatusService
    private let whatsNewService: WhatsNewService
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initializer
    
    init(
        onboardingStatusService: OnboardingStatusService,
        whatsNewService: WhatsNewService
    ) {
        self.onboardingStatusService = onboardingStatusService
        self.whatsNewService = whatsNewService
        
        // 初始化时，直接从服务中读取当前状态
        let hasCompletedOnboarding = onboardingStatusService.hasCompletedOnboarding
        self.shouldShowOnboarding = !hasCompletedOnboarding
        
        // 只有在完成引导页后，才需要判断是否显示What's New
        self.shouldShowWhatsNew = hasCompletedOnboarding && whatsNewService.shouldShowWhatsNew
        
        subscribeToOnboardingChanges()
    }
    
    // MARK: - Public Methods
    
    /// 当用户完成引导页时，调用此方法。
    func completeOnboarding() {
        onboardingStatusService.markAsCompleted()
        
        // 完成引导后，重新检查是否需要显示What's New
        self.shouldShowWhatsNew = whatsNewService.shouldShowWhatsNew
    }
    
    /// 当用户关闭“What's New”页面时调用。
    func completeWhatsNew() {
        whatsNewService.markCurrentVersionAsSeen()
        self.shouldShowWhatsNew = false // 直接将状态设置为false，关闭视图
    }
    
    // MARK: - Private Methods
    
    /// 订阅引导页完成状态的变化。
    private func subscribeToOnboardingChanges() {
        onboardingStatusService.hasCompletedOnboardingPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] hasCompleted in
                self?.shouldShowOnboarding = !hasCompleted
                print("🔄 AppViewModel: 引导页状态已更新 -> 应该显示: \(!hasCompleted)")
            }
            .store(in: &cancellables)
    }
}
