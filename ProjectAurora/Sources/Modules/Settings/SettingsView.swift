import SwiftUI

/// `SettingsView` 提供了用户账户、订阅和应用信息的展示界面。
///
/// 它遵循标准的iOS设置页面布局，使用`List`来组织内容。
/// 整个视图的数据都来自于`SettingsViewModel`。
struct SettingsView: View {
    
    @StateObject var viewModel: SettingsViewModel
    @Environment(\.dismiss) var dismiss
    
    // 主题模式持久化：system/light/dark
    @AppStorage("themeMode") private var themeModeRaw: String = ThemeMode.system.rawValue
    private var themeModeBinding: Binding<ThemeMode> {
        Binding<ThemeMode>(
            get: { ThemeMode(rawValue: themeModeRaw) ?? .system },
            set: { themeModeRaw = $0.rawValue }
        )
    }
    
    var body: some View {
        NavigationView {
            List {
                // MARK: - 账户部分
                Section(header: Text("账户")) {
                    HStack {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.largeTitle)
                            .foregroundStyle(Theme.Colors.accent)
                        
                        VStack(alignment: .leading) {
                            Text(viewModel.userDisplayName)
                                .font(Theme.Fonts.headline)
                            Text(viewModel.userEmail)
                                .font(.subheadline)
                                .foregroundColor(Theme.Colors.secondaryText)
                        }
                    }
                    .padding(.vertical, Theme.Spacing.small)
                }
                
                // MARK: - 订阅部分
                Section(header: Text("订阅")) {
                    HStack {
                        Text("当前状态")
                        Spacer()
                        subscriptionStatusView
                    }
                    
                    // 只有在未订阅时才显示“管理订阅”按钮
                    if !viewModel.subscriptionStatus.isActive {
                        Button("管理订阅") {
                            // TODO: 在这里弹出付费墙
                        }
                    }
                }
                
                // MARK: - 外观
                Section(header: Text("外观")) {
                    Picker("主题模式", selection: themeModeBinding) {
                        Text("跟随系统").tag(ThemeMode.system)
                        Text("浅色").tag(ThemeMode.light)
                        Text("深色").tag(ThemeMode.dark)
                    }
                    .pickerStyle(.segmented)
                }
                
                // MARK: - 关于部分
                Section(header: Text("关于")) {
                    Link("隐私政策", destination: URL(string: "https://www.apple.com")!)
                    Link("服务条款", destination: URL(string: "https://www.apple.com")!)
                }
            }
            .listStyle(InsetGroupedListStyle()) // 使用现代的列表样式
            .navigationTitle("设置")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("完成") {
                        dismiss()
                    }
                    .tint(Color(Theme.Colors.primaryText))
                }
            }
        }
    }
    
    /// 根据订阅状态返回不同的视图
    @ViewBuilder
    private var subscriptionStatusView: some View {
        switch viewModel.subscriptionStatus {
        case .notSubscribed:
            Text("未订阅")
                .foregroundColor(Theme.Colors.secondaryText)
        case .subscribed(let planName):
            Text(planName)
                .fontWeight(.semibold)
                .foregroundColor(.green)
        case .inTrial(let planName, _):
            Text("试用中: \(planName)")
                .fontWeight(.semibold)
                .foregroundColor(.blue)
        }
    }
}

// MARK: - Preview
#Preview {
    // 创建模拟服务用于预览
    let authService = MockAuthenticationService(isLoggedIn: true)
    let monetizationService = MockMonetizationService(initialStatus: .subscribed(planName: "年度会员"))
    
    let viewModel = SettingsViewModel(
        authService: authService,
        monetizationService: monetizationService
    )
    
    return SettingsView(viewModel: viewModel)
}
