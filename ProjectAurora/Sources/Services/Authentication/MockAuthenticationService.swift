/// 一个用于测试和UI开发的`AuthenticationService`模拟实现。
///
/// 这个类模拟了真实认证服务的行为，无需任何网络请求或后端设置。
/// 它允许我们快速构建依赖用户认证状态的UI和逻辑原型。
/// 我们在这里使用一个类并使其成为`ObservableObject`，以便视图
/// 可以订阅认证状态的变化（例如，当用户登录或登出时）。RootViewModel

import Foundation
import Combine

class MockAuthenticationService: AuthenticationService, ObservableObject {
    
    @Published private var currentUser: User?
    
    // 实现协议的新要求，将内部的 @Published 属性转换为一个标准的发布者
    var userPublisher: AnyPublisher<User?, Never> {
        $currentUser.eraseToAnyPublisher()
    }

    init(isLoggedIn: Bool = false) {
        if isLoggedIn {
            self.currentUser = User(uid: "mock_user_123", email: "mock.user@aurora.com", displayName: "模拟用户")
        } else {
            self.currentUser = nil
        }
    }
    
    func signInWithApple() async throws -> User {
    try await _Concurrency.Task.sleep(nanoseconds: 1_000_000_000)
        print("🤖 MockAuth: 正在模拟Apple登录...")
        let mockUser = User(uid: "mock_user_123", email: "mock.user@aurora.com", displayName: "模拟用户")
        self.currentUser = mockUser
        print("🤖 MockAuth: 用户已登录: \(mockUser.displayName ?? "N/A")")
        return mockUser
    }
    
    func signOut() {
        print("🤖 MockAuth: 正在登出用户...")
        self.currentUser = nil
        print("🤖 MockAuth: 用户已登出。")
    }
    
    func getCurrentUser() -> User? {
        return self.currentUser
    }
}
