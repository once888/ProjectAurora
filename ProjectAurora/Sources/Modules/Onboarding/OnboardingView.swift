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
            systemImageName: "sparkles",
            title: "捕捉开发瞬间",
            description: "像 flomo 一样轻落笔记，把灵感、卡点与下一步动作用片段记录下来。"
        ),
        OnboardingPage(
            systemImageName: "number",
            title: "标签驱动回溯",
            description: "以标签梳理项目脉络，任意时间都能迅速定位当时的思考与决策。"
        ),
        OnboardingPage(
            systemImageName: "waveform.path.ecg",
            title: "读懂情绪与节奏",
            description: "统计字数、情绪和主题占比，帮助你在开发节奏起伏中找到稳态。"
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
        VStack(spacing: Theme.Spacing.xlarge) {
            welcomeHeader

            // 使用TabView和PageTabViewStyle创建可滑动的页面效果
            TabView(selection: $viewModel.currentPageIndex) {
                ForEach(viewModel.pages.indices, id: \.self) { index in
                    OnboardingPageView(page: viewModel.pages[index])
                        .tag(index)
                }
            }
#if os(iOS) || os(tvOS)
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never)) // 隐藏默认的页码点
#else
            .tabViewStyle(DefaultTabViewStyle())
#endif
            .animation(.easeInOut, value: viewModel.currentPageIndex)
            
            // 自定义的页码指示器和按钮
            footerView
                .padding(.bottom, 40)
        }
        .background(Theme.Colors.background)
        .edgesIgnoringSafeArea(.all)
    }
    
    private var welcomeHeader: some View {
        VStack(spacing: Theme.Spacing.small) {
            Text("Dev Diary")
                .font(Theme.Fonts.largeTitle)
                .foregroundColor(Theme.Colors.primaryText)

            Text("记录开发过程中的灵感 · 卡点 · 情绪")
                .font(Theme.Fonts.callout)
                .foregroundColor(Theme.Colors.secondaryText)
        }
        .padding(.top, Theme.Spacing.xxlarge)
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
                    Text("开启日记")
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
