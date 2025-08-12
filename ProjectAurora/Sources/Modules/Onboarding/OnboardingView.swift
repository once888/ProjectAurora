import SwiftUI

// MARK: - Data Model
/// 代表引导页中的单个页面。
/// 这种数据驱动的方式让我们可以轻松地在未来添加、删除或修改引导页内容。
struct OnboardingPage: Identifiable {
    let id = UUID()
    let systemImageName: String
    let title: String
    let description: String
}

// MARK: - ViewModel
/// 负责管理引导页的状态和数据。
@MainActor
class OnboardingViewModel: ObservableObject {
    /// 引导页的所有页面数据。
    let pages: [OnboardingPage] = [
        OnboardingPage(
            systemImageName: "bolt.fill",
            title: "极速构建",
            description: "基于顶级架构，将数月的开发时间缩短至数天，让您专注于最核心的业务。"
        ),
        OnboardingPage(
            systemImageName: "chart.line.uptrend.xyaxis",
            title: "智能增长",
            description: "内置A/B测试与数据分析套件，让您的每一次产品迭代都有数据支撑，科学提升收益。"
        ),
        OnboardingPage(
            systemImageName: "macbook.and.iphone",
            title: "全平台覆盖",
            description: "一次开发，原生支持iOS, iPadOS, macOS甚至visionOS，轻松触达更广阔的市场。"
        )
    ]
    
    /// 当前显示的页面索引。
    @Published var currentPageIndex = 0
}

// MARK: - View
/// 引导页的主视图。
struct OnboardingView: View {
    
    @StateObject private var viewModel = OnboardingViewModel()
    
    /// 一个回调闭包，当用户完成引导时调用。
    var onComplete: () -> Void
    
    var body: some View {
        VStack {
            // 使用TabView和PageTabViewStyle创建可滑动的页面效果
            TabView(selection: $viewModel.currentPageIndex) {
                ForEach(viewModel.pages.indices, id: \.self) { index in
                    OnboardingPageView(page: viewModel.pages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never)) // 隐藏默认的页码点
            .animation(.easeInOut, value: viewModel.currentPageIndex)
            
            // 自定义的页码指示器和按钮
            footerView
                .padding(.bottom, 40)
        }
        .background(Theme.Colors.background)
        .edgesIgnoringSafeArea(.all)
    }
    
    /// 底部的页码指示器和操作按钮
    private var footerView: some View {
        HStack {
            // 自定义页码点
            HStack(spacing: 8) {
                ForEach(viewModel.pages.indices, id: \.self) { index in
                    Circle()
                        .fill(index == viewModel.currentPageIndex ? Color.primary : Color.secondary.opacity(0.5))
                        .frame(width: 8, height: 8)
                }
            }
            
            Spacer()
            
            // 在最后一页显示“开始使用”按钮，否则显示“下一步”
            if viewModel.currentPageIndex == viewModel.pages.count - 1 {
                Button(action: onComplete) {
                    Text("开始使用")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.primaryButtonText)
                        .padding(.horizontal, Theme.Spacing.large)
                        .padding(.vertical, Theme.Spacing.medium)
                        .background(Theme.Colors.primaryButtonBackground)
                        .cornerRadius(Theme.Radii.standard)
                }
            } else {
                Button(action: {
                    viewModel.currentPageIndex += 1
                }) {
                    Text("下一步")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.primaryText)
                }
            }
        }
        .padding(.horizontal, 30)
    }
}

/// 用于显示单个引导页内容的子视图
struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: Theme.Spacing.xlarge) {
            Image(systemName: page.systemImageName)
                .font(.system(size: 100, weight: .bold))
                .foregroundStyle(Theme.Colors.accent)
            
            VStack(spacing: Theme.Spacing.medium) {
                Text(page.title)
                    .font(Theme.Fonts.largeTitle)
                    .foregroundColor(Theme.Colors.primaryText)
                
                Text(page.description)
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    OnboardingView(onComplete: {
        print("Onboarding a été complété!")
    })
}
