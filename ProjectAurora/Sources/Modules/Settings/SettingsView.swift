import SwiftUI

/// `SettingsView` 提供了用户账户、订阅和应用信息的展示界面。
///
/// 它遵循标准的iOS设置页面布局，使用`List`来组织内容。
/// 整个视图的数据都来自于`SettingsViewModel`。
struct SettingsView: View {
    
    @StateObject var viewModel: SettingsViewModel
    @Environment(\.dismiss) var dismiss

    // 仅保留主题模式开关，避免视图过度复杂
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
                Section {
                    profileHeader
                        .padding(.vertical, Theme.Spacing.small)
                } header: {
                    Text("个人资料")
                }

                Section("通用设置") {
                    Picker("主题模式", selection: themeModeBinding) {
                        Text("跟随系统").tag(ThemeMode.system)
                        Text("浅色").tag(ThemeMode.light)
                        Text("深色").tag(ThemeMode.dark)
                    }
                    .pickerStyle(.segmented)
                }
            }
#if os(macOS)
            .listStyle(.inset)
#else
            .listStyle(.insetGrouped)
#endif
            .navigationTitle("设置")
            .toolbar {
#if os(iOS) || os(tvOS)
                ToolbarItem(placement: .cancellationAction) {
                    Button("完成") { dismiss() }
                }
#endif
#if os(macOS)
                ToolbarItem(placement: .cancellationAction) {
                    Button("完成") { dismiss() }
                }
#endif
            }
        }
    }
}

private extension SettingsView {
    var profileHeader: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.large) {
            ZStack {
                Circle()
                    .fill(Theme.Colors.accentColor.opacity(0.15))
                    .frame(width: 56, height: 56)
                Text(profileInitial)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(Theme.Colors.accentColor)
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.small * 0.5) {
                Text(viewModel.userDisplayName)
                    .font(Theme.Fonts.headline)
                    .foregroundStyle(Theme.Colors.primaryText)
                Text(viewModel.userEmail)
                    .font(Theme.Fonts.callout)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("个人资料")
        .accessibilityValue("姓名：\(viewModel.userDisplayName)，邮箱：\(viewModel.userEmail)")
    }

    var profileInitial: String {
        guard let initial = viewModel.userDisplayName.first else { return "我" }
        return String(initial).uppercased()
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
