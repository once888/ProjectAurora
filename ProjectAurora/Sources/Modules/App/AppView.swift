import SwiftUI

/// `AppView` 是应用程序的真正根视图，是所有视图的容器。
///
/// 它由`AppViewModel`驱动，负责在引导页和主应用内容之间进行切换。
struct AppView: View {
    
    /// App的顶层ViewModel。
    @StateObject var viewModel: AppViewModel
    
    // AppView需要持有所有服务，以便在需要时将它们传递给子视图（如RootView）。
    let authService: AuthenticationService
    let monetizationService: MonetizationService
    
    var body: some View {
        // 使用ZStack和过渡动画来实现平滑的视图切换
        ZStack {
            if viewModel.shouldShowOnboarding {
                OnboardingView(onComplete: {
                    // 当引导页完成时，调用ViewModel的方法来更新状态
                    viewModel.completeOnboarding()
                })
                .transition(.asymmetric(insertion: .move(edge: .leading), removal: .move(edge: .leading)))
            } else {
                // 当引导页完成后，显示主应用视图（RootView）
                RootView(
                    viewModel: RootViewModel(authService: authService),
                    authService: authService,
                    monetizationService: monetizationService
                )
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .trailing)))
            }
        }
        .animation(.easeInOut(duration: 0.5), value: viewModel.shouldShowOnboarding)
    }
}
