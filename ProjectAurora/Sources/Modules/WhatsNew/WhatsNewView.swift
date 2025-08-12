import SwiftUI

// MARK: - Data Model
/// 代表“What's New”界面上展示的单个新特性。
struct WhatsNewItem: Identifiable {
    let id = UUID()
    let systemImageName: String
    let title: String
    let subtitle: String
}

// MARK: - ViewModel
/// 负责提供“What's New”界面的数据。
@MainActor
class WhatsNewViewModel: ObservableObject {
    
    /// 当前版本的新特性列表。
    /// 未来可以从服务器动态获取，现在我们先硬编码。
    let items: [WhatsNewItem] = [
        WhatsNewItem(
            systemImageName: "gearshape.2.fill",
            title: "全新设置页面",
            subtitle: "现在您可以在全新的设置页面中管理您的账户和订阅状态。"
        ),
        WhatsNewItem(
            systemImageName: "dollarsign.circle.fill",
            title: "应用内购买",
            subtitle: "我们已上线订阅功能，解锁高级版以获取所有功能。"
        ),
        WhatsNewItem(
            systemImageName: "wand.and.stars",
            title: "视觉主题引擎",
            subtitle: "整个App的UI已由全新的主题引擎驱动，为您带来更统一的视觉体验。"
        )
    ]
    
    /// 获取当前应用的版本号字符串。
    var currentAppVersion: String {
        "版本 " + (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0")
    }
}

// MARK: - View
/// “What's New”界面，用于向用户展示最新版本的更新内容。
struct WhatsNewView: View {
    
    @StateObject private var viewModel = WhatsNewViewModel()
    
    /// 当用户点击“继续”按钮时调用的回调。
    var onComplete: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 30)
            
            // 标题部分
            Text("新功能")
                .font(.system(size: 40, weight: .bold))
                .foregroundColor(Theme.Colors.primaryText)
            
            Text(viewModel.currentAppVersion)
                .font(Theme.Fonts.headline)
                .foregroundColor(Theme.Colors.secondaryText)
            
            Spacer(minLength: 40)
            
            // 特性列表
            VStack(alignment: .leading, spacing: Theme.Spacing.xlarge) {
                ForEach(viewModel.items) { item in
                    WhatsNewItemView(item: item)
                }
            }
            .padding(.horizontal, 30)
            
            Spacer()
            
            // 继续按钮
            Button(action: onComplete) {
                Text("继续")
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.primaryButtonText)
                    .frame(height: 55)
                    .frame(maxWidth: .infinity)
                    .background(Theme.Colors.accent)
                    .cornerRadius(Theme.Radii.standard)
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 40)
        }
        .background(Theme.Colors.background)
    }
}

/// 用于显示单个新特性项目的子视图
struct WhatsNewItemView: View {
    let item: WhatsNewItem
    
    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.medium) {
            Image(systemName: item.systemImageName)
                .font(.title)
                .foregroundStyle(Theme.Colors.accent)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                Text(item.title)
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.primaryText)
                
                Text(item.subtitle)
                    .font(.subheadline)
                    .foregroundColor(Theme.Colors.secondaryText)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    WhatsNewView(onComplete: {
        print("What's New is complete!")
    })
}
