import SwiftUI

struct RootView: View {
    
    @StateObject var viewModel: RootViewModel
    
    // RootView现在持有所有需要的服务，以便创建子视图的ViewModel
    let authService: AuthenticationService
    let monetizationService: MonetizationService
    
    // 用于控制付费墙和设置页sheet是否显示的本地状态
    @State private var isShowingPaywall = false
    @State private var isShowingSettings = false
    
    var body: some View {
        tabContainer
            // 付费墙
            .sheet(isPresented: $isShowingPaywall) {
                let paywallViewModel = PaywallViewModel(monetizationService: monetizationService)
                PaywallView(viewModel: paywallViewModel)
            }
            // 设置
            .sheet(isPresented: $isShowingSettings) {
                let settingsViewModel = SettingsViewModel(
                    authService: authService,
                    monetizationService: monetizationService
                )
                SettingsView(viewModel: settingsViewModel)
            }
    }
    
    // Tab 容器：始终展示底部导航，最后一个为“我的”并提供登录
    private var tabContainer: some View {
        TabView {
            homeTab
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("首页")
                }
            exploreTab
                .tabItem {
                    Image(systemName: "sparkles")
                    Text("发现")
                }
            profileTab
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("我的")
                }
        }
    }
    
    // 首页 Tab：核心功能与升级入口
    private var homeTab: some View {
        NavigationView {
            VStack(spacing: Theme.Spacing.medium) {
                Spacer()
                Text("欢迎使用 Project Aurora")
                    .font(Theme.Fonts.largeTitle)
                    .foregroundColor(Theme.Colors.primaryText)
                HStack {
                    Text("当前用户:")
                    Text(viewModel.userDisplayName)
                        .fontWeight(.semibold)
                        .foregroundStyle(Theme.Colors.accent)
                }
                .font(Theme.Fonts.title2)
                Button(action: { isShowingPaywall = true }) {
                    HStack {
                        Image(systemName: "star.fill")
                        Text("升级到高级版")
                    }
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.primaryButtonText)
                    .padding(Theme.Spacing.medium)
                    .frame(maxWidth: .infinity)
                    .background(Theme.Colors.accent)
                    .cornerRadius(Theme.Radii.standard)
                }
                .padding(.top, Theme.Spacing.xlarge)
                .padding(.horizontal)
                Spacer()
            }
            .navigationTitle("首页")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { isShowingSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .font(Theme.Fonts.headline)
                            .foregroundStyle(Theme.Colors.accent)
                    }
                }
            }
        }
    }
    
    // 发现 Tab：占位示例，可替换为真实功能
    private var exploreTab: some View {
        NavigationView {
            VStack(spacing: Theme.Spacing.medium) {
                Image(systemName: "globe")
                    .font(.system(size: 60))
                    .foregroundStyle(Theme.Colors.accent)
                Text("发现精彩内容")
                    .font(Theme.Fonts.title2)
                    .foregroundColor(Theme.Colors.primaryText)
            }
            .navigationTitle("发现")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    // 我的 Tab：未登录显示登录按钮，已登录显示信息与登出
    private var profileTab: some View {
        NavigationView {
            VStack(spacing: Theme.Spacing.large) {
                Spacer()
                if viewModel.isAuthenticated {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(Theme.Colors.accent)
                    Text(viewModel.userDisplayName)
                        .font(Theme.Fonts.title2)
                        .foregroundColor(Theme.Colors.primaryText)
                    Button(action: { viewModel.signOut() }) {
                        Text("退出登录")
                            .font(Theme.Fonts.headline)
                            .foregroundColor(Theme.Colors.destructiveText)
                    }
                } else {
                    Image(systemName: "person.crop.circle.badge.plus")
                        .font(.system(size: 80))
                        .foregroundStyle(Theme.Colors.accent)
                    Text("登录以同步与个性化")
                        .font(Theme.Fonts.title2)
                        .foregroundColor(Theme.Colors.primaryText)
                    Button(action: { viewModel.signIn() }) {
                        HStack {
                            Image(systemName: "apple.logo")
                            Text("使用 Apple 登录")
                        }
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.primaryButtonText)
                        .frame(height: 55)
                        .frame(maxWidth: .infinity)
                        .background(Theme.Colors.primaryButtonBackground)
                        .cornerRadius(Theme.Radii.standard)
                    }
                    .padding(.horizontal, Theme.Spacing.medium)
                }
                Spacer()
            }
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Preview
#Preview {
    let authService = MockAuthenticationService(isLoggedIn: true)
    let monetizationService = MockMonetizationService()
    let viewModel = RootViewModel(authService: authService)
    
    return RootView(
        viewModel: viewModel,
        authService: authService,
        monetizationService: monetizationService
    )
}
