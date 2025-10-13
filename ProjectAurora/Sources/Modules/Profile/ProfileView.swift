import SwiftUI

/// 精简版的「我的」页面，围绕个人信息、积分与统计三个核心区域。
struct ProfileView: View {
    @ObservedObject var viewModel: ProfileViewModel
    let onShowSettings: () -> Void
    let onShowPaywall: () -> Void
    let onSwitchToHome: () -> Void
    let onSwitchToExplore: () -> Void
    let onSignIn: () -> Void
    let onSignOut: () -> Void

    @State private var isShowingStats = false
    @State private var alertKind: AlertKind?

    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(
                colors: [Color(red: 0.98, green: 0.92, blue: 1.0), Color(red: 0.89, green: 0.97, blue: 1.0)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    profileCard
                    actionRow
                    statsCard
                    if viewModel.isAuthenticated {
                        logoutButton
                    } else {
                        loginButton
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 36)
                .padding(.bottom, 44)
            }
        }
        .sheet(isPresented: $isShowingStats) {
            ProductivityStatsView()
        }
        .alert(item: $alertKind, content: alert(for:))
    }
}

// MARK: - Layout Sections
private extension ProfileView {
    var profileCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 16) {
                Button(action: handleAvatarTap) {
                    ZStack {
                        Circle()
                            .fill(viewModel.isAuthenticated ? Color.blue.opacity(0.15) : Color.gray.opacity(0.2))
                            .frame(width: 70, height: 70)
                        Image(systemName: viewModel.isAuthenticated ? "person.crop.circle.fill" : "person.crop.circle")
                            .font(.system(size: 42))
                            .foregroundColor(viewModel.isAuthenticated ? Color.blue : Color.gray)
                    }
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 8) {
                    Button(action: handleAvatarTap) {
                        Text(displayName)
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(Color.primary)
                    }
                    .buttonStyle(.plain)

                    Label(emailText, systemImage: "envelope.fill")
                        .font(.subheadline)
                        .foregroundColor(Color.secondary)

                    HStack(spacing: 8) {
                        statusBadge(text: subscriptionLabel, color: subscriptionColor)
                        statusBadge(text: viewModel.isAuthenticated ? "已同步" : "未登录", color: viewModel.isAuthenticated ? Color.green : Color.orange)
                    }
                }

                Spacer(minLength: 0)
            }

            Divider().padding(.vertical, 4)

            if viewModel.isAuthenticated {
                HStack {
                    Label("账号 ID", systemImage: "number")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(viewModel.userId.isEmpty ? "--" : viewModel.userId)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: Color.black.opacity(0.06), radius: 20, x: 0, y: 12)
    }

    var actionRow: some View {
        HStack(spacing: 16) {
            ProfileActionButton(
                title: "设置",
                subtitle: "管理个人偏好",
                icon: "slider.horizontal.3",
                tint: Color.blue
            ) {
                onShowSettings()
            }

            ProfileActionButton(
                title: "积分",
                subtitle: pointsSubtitle,
                icon: "gift.fill",
                tint: Color.purple
            ) {
                handlePointsTap()
            }
        }
    }

    var statsCard: some View {
        Button(action: handleStatisticsTap) {
            HStack(alignment: .center, spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.orange.opacity(0.15))
                        .frame(width: 60, height: 60)
                    Image(systemName: "chart.bar.fill")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundColor(Color.orange)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("任务统计")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color.primary)
                    Text("查看番茄工作法的连续性热力图")
                        .font(.subheadline)
                        .foregroundColor(Color.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color.secondary)
            }
            .padding(18)
            .background(Color.white.opacity(0.94))
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: Color.black.opacity(0.05), radius: 18, x: 0, y: 10)
        }
        .buttonStyle(.plain)
    }

    var loginButton: some View {
        Button(action: onSignIn) {
            HStack(spacing: 12) {
                Image(systemName: "person.crop.circle.badge.plus")
                Text("登录以同步和备份任务")
            }
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.black.opacity(0.85))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .padding(.top, 10)
    }

    var logoutButton: some View {
        Button(action: onSignOut) {
            Text("退出登录")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color.red)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.92))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 6)
        }
        .padding(.top, 10)
    }
}

// MARK: - Helpers
private extension ProfileView {
    var displayName: String {
        viewModel.isAuthenticated ? viewModel.displayName : "未登录"
    }

    var emailText: String {
        viewModel.isAuthenticated ? viewModel.email : "未绑定邮箱"
    }

    var subscriptionLabel: String {
        switch viewModel.subscriptionStatus {
        case .subscribed:
            return "Aurora+ 会员"
        case .inTrial:
            return "试用中"
        case .notSubscribed:
            return "免费版"
        }
    }

    var subscriptionColor: Color {
        switch viewModel.subscriptionStatus {
        case .subscribed:
            return Color.orange
        case .inTrial:
            return Color.blue
        case .notSubscribed:
            return Color.green
        }
    }

    var pointsSubtitle: String {
        viewModel.isAuthenticated ? "当前积分 0" : "登录后查看"
    }

    var isVip: Bool {
        if case .subscribed = viewModel.subscriptionStatus { return true }
        return false
    }

    func statusBadge(text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(color)
            .padding(.vertical, 4)
            .padding(.horizontal, 10)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }

    func handleAvatarTap() {
        if viewModel.isAuthenticated {
            // 头像区域可考虑进入账号管理，这里暂时复用设置
            onShowSettings()
        } else {
            onSignIn()
        }
    }

    func handlePointsTap() {
        guard viewModel.isAuthenticated else {
            alertKind = .signIn
            return
        }
        alertKind = .points
    }

    func handleStatisticsTap() {
        guard viewModel.isAuthenticated else {
            alertKind = .signIn
            return
        }
        guard isVip else {
            alertKind = .paywall
            return
        }
        isShowingStats = true
    }

    func alert(for kind: AlertKind) -> Alert {
        switch kind {
        case .signIn:
            return Alert(
                title: Text("需要登录"),
                message: Text("登录后即可查看积分与任务统计。"),
                primaryButton: .default(Text("去登录"), action: onSignIn),
                secondaryButton: .cancel()
            )
        case .paywall:
            return Alert(
                title: Text("仅限会员"),
                message: Text("升级至 Aurora+ 即可解锁任务统计热力图。"),
                primaryButton: .default(Text("立即升级"), action: onShowPaywall),
                secondaryButton: .cancel()
            )
        case .points:
            return Alert(
                title: Text("积分系统"),
                message: Text("积分功能即将上线，敬请期待！"),
                dismissButton: .default(Text("好的"))
            )
        }
    }
}

// MARK: - Alerts
private extension ProfileView {
    enum AlertKind: Identifiable {
        case signIn
        case paywall
        case points

        var id: Int {
            switch self {
            case .signIn: return 0
            case .paywall: return 1
            case .points: return 2
            }
        }
    }
}

// MARK: - Components
private struct ProfileActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    ZStack {
                        Circle()
                            .fill(iconGradient)
                            .frame(width: 54, height: 54)
                        Image(systemName: icon)
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(tint)
                    }

                    Spacer()

                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(tint.opacity(0.8))
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 20)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, minHeight: 136)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .fill(cardGradient)
                    )
            )
            .shadow(color: tint.opacity(0.18), radius: 14, x: 0, y: 10)
        }
        .buttonStyle(.plain)
    }

    private var cardGradient: LinearGradient {
        LinearGradient(
            colors: [tint.opacity(0.12), tint.opacity(0.04)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var iconGradient: LinearGradient {
        LinearGradient(
            colors: [tint.opacity(0.25), tint.opacity(0.08)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Stats Sheet
private struct ProductivityStatsView: View {
    private let heatmap = ProductivityStatsView.generateHeatmap()
    private let columns = 14

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                VStack(alignment: .leading, spacing: 24) {
                    Text("番茄热力图")
                        .font(.title2.bold())
                        .foregroundColor(.white)

                    Text("最近 14 周的番茄完成情况")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.6))

                    heatmapGrid

                    HStack {
                        Text("七月八月")
                        Spacer()
                        Text("九月")
                        Spacer()
                        Text("十月")
                    }
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.5))

                    Spacer()
                }
                .padding(24)
            }
            .navigationTitle("任务统计")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var heatmapGrid: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(0..<7, id: \.self) { row in
                HStack(spacing: 6) {
                    ForEach(0..<columns, id: \.self) { column in
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(color(for: heatmap[row][column]))
                            .frame(width: 18, height: 18)
                    }
                }
            }
        }
    }

    private func color(for value: Double) -> Color {
        switch value {
        case 0:
            return Color(white: 0.20)
        case 0..<0.3:
            return Color(red: 0.16, green: 0.24, blue: 0.18)
        case 0.3..<0.6:
            return Color(red: 0.20, green: 0.32, blue: 0.21)
        case 0.6..<0.9:
            return Color(red: 0.28, green: 0.44, blue: 0.28)
        default:
            return Color(red: 0.36, green: 0.58, blue: 0.36)
        }
    }

    private static func generateHeatmap() -> [[Double]] {
        (0..<7).map { _ in
            (0..<14).map { _ in Double.random(in: 0...1).rounded(toPlaces: 2) }
        }
    }
}

private extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let factor = pow(10.0, Double(places))
        return (self * factor).rounded() / factor
    }
}
