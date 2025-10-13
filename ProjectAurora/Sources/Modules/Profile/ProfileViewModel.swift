import Foundation
import Combine

/// `ProfileViewModel` 聚合了用户信息与会员状态，为个人主页提供实时数据。
@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var displayName: String = "访客"
    @Published var email: String = ""
    @Published var userId: String = ""
    @Published var isAuthenticated: Bool = false
    @Published var subscriptionStatus: SubscriptionStatus = .notSubscribed

    private let authService: AuthenticationService
    private let monetizationService: MonetizationService
    private var cancellables = Set<AnyCancellable>()

    init(authService: AuthenticationService, monetizationService: MonetizationService) {
        self.authService = authService
        self.monetizationService = monetizationService

        subscribeToAuthChanges()
        subscribeToMonetizationChanges()
    }

    private func subscribeToAuthChanges() {
        authService.userPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] user in
                guard let self = self else { return }
                self.isAuthenticated = user != nil
                self.displayName = user?.displayName ?? "访客"
                self.email = user?.email ?? "未绑定邮箱"
                self.userId = user?.uid ?? ""
            }
            .store(in: &cancellables)
    }

    private func subscribeToMonetizationChanges() {
        monetizationService.subscriptionStatusPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                self?.subscriptionStatus = status
            }
            .store(in: &cancellables)
    }
}
