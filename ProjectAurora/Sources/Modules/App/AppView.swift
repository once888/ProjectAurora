import SwiftUI

/// `AppView` 是应用程序的真正根视图，是所有视图的容器。
///
/// 它由`AppViewModel`驱动，负责在引导页、“What's New”和主应用内容之间进行切换。
struct AppView: View {
    
    @StateObject var viewModel: AppViewModel
    
    let authService: AuthenticationService
    let monetizationService: MonetizationService
    let templateRepository: TemplatePackRepository
    let templatePreferenceService: TemplatePreferenceService
    let analyticsService: AnalyticsService
    
    var body: some View {
        // 使用ZStack来管理顶层视图的切换，并为每个切换添加动画
        ZStack {
            if viewModel.shouldShowOnboarding {
                OnboardingView(onComplete: {
                    viewModel.completeOnboarding()
                })
                .transition(.asymmetric(insertion: .move(edge: .leading), removal: .move(edge: .leading)))
            } else if viewModel.shouldShowWhatsNew {
                // 新增逻辑：如果需要，显示版本新特性页面
                WhatsNewView(onComplete: {
                    viewModel.completeWhatsNew()
                })
                .transition(.asymmetric(insertion: .move(edge: .bottom), removal: .identity))
            } else {
                // 如果都不需要，显示主应用视图
                RootView(
                    viewModel: RootViewModel(
                        authService: authService,
                        templatePreferenceService: templatePreferenceService,
                        templateRepository: templateRepository
                    ),
                    authService: authService,
                    monetizationService: monetizationService,
                    templatePreferenceService: templatePreferenceService,
                    templateRepository: templateRepository,
                    analyticsService: analyticsService
                )
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .trailing)))
            }
        }
        .animation(.easeInOut(duration: 0.5), value: viewModel.shouldShowOnboarding)
        .animation(.easeInOut, value: viewModel.shouldShowWhatsNew)
    }
}
