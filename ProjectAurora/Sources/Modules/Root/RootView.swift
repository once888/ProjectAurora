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
        if viewModel.isAuthenticated {
            mainContentView
                // 附加付费墙的sheet
                .sheet(isPresented: $isShowingPaywall) {
                    let paywallViewModel = PaywallViewModel(monetizationService: monetizationService)
                    PaywallView(viewModel: paywallViewModel)
                }
                // 附加设置页的sheet
                .sheet(isPresented: $isShowingSettings) {
                    let settingsViewModel = SettingsViewModel(
                        authService: authService,
                        monetizationService: monetizationService
                    )
                    SettingsView(viewModel: settingsViewModel)
                }
        } else {
            welcomeView
        }
    }
    
    private var welcomeView: some View {
        // ... (这部分代码没有变化，保持原样)
        VStack(spacing: Theme.Spacing.large) {
            Spacer()
            Image(systemName: "sparkles").font(.system(size: 80)).foregroundStyle(Theme.Colors.accent)
            Text("欢迎来到 Project Aurora").font(Theme.Fonts.largeTitle).foregroundColor(Theme.Colors.primaryText)
            Text("一个由您和AI共同打造的现代化App框架.").font(Theme.Fonts.headline).foregroundColor(Theme.Colors.secondaryText).multilineTextAlignment(.center).padding(.horizontal)
            Spacer()
            Button(action: { viewModel.signIn() }) {
                HStack {
                    Image(systemName: "apple.logo")
                    Text("使用 Apple 登录")
                }
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.primaryButtonText)
                .frame(height: 55).frame(maxWidth: .infinity)
                .background(Theme.Colors.primaryButtonBackground)
                .cornerRadius(Theme.Radii.standard)
            }
            .padding([.horizontal, .bottom], Theme.Spacing.medium)
        }
        .background(Theme.Colors.background)
        .edgesIgnoringSafeArea(.all)
    }
    
    private var mainContentView: some View {
        NavigationView { // 将主内容包装在NavigationView中以显示标题和工具栏按钮
            VStack(spacing: Theme.Spacing.medium) {
                
                Spacer()
                
                Text("登录成功！")
                    .font(Theme.Fonts.largeTitle)
                    .foregroundColor(Theme.Colors.primaryText)
                
                HStack {
                    Text("当前用户:")
                    Text(viewModel.userDisplayName)
                        .fontWeight(.semibold)
                        .foregroundStyle(Theme.Colors.accent)
                }
                .font(Theme.Fonts.title2)
                
                Button(action: {
                    isShowingPaywall = true
                }) {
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
                
                Button(action: {
                    viewModel.signOut()
                }) {
                    Text("登出")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.destructiveText)
                }
                .padding(.bottom)
            }
            .navigationTitle("主页")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        isShowingSettings = true // 点击时，弹出设置页面
                    }) {
                        Image(systemName: "gearshape.fill")
                            .font(Theme.Fonts.headline)
                            .foregroundStyle(Theme.Colors.accent)
                    }
                }
            }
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
