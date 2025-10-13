import Foundation
import Combine
import Supabase

// We need UIKit to get the top window for the Apple Sign-In presentation.
// We use canImport to ensure this code doesn't break on non-UIKit platforms like macOS.
#if canImport(UIKit)
import UIKit
#endif

/// 使用 Supabase 实现的真实认证服务。
///
/// 这个类封装了所有与 Supabase GoTrue（认证服务）的交互。
class SupabaseAuthenticationService: AuthenticationService {
    
    // MARK: - Properties
    
    /// Supabase 客户端的单例。
    /// 我们从 `BackendConfiguration` 中获取 URL 和 Key 来初始化它。
    private let client = SupabaseClient(
        supabaseURL: BackendConfiguration.Supabase.url,
        supabaseKey: BackendConfiguration.Supabase.anonKey
    )
    
    /// 将 Supabase 的认证状态变化桥接到我们的 Combine 发布者。
    /// 说明：Supabase 的 `authStateChanges` 在新版本中是异步序列，不直接是 Combine Publisher，
    /// 因此这里用 PassthroughSubject 进行桥接，保证对外 API 恒为 AnyPublisher。
    private let userSubject = PassthroughSubject<User?, Never>()
    var userPublisher: AnyPublisher<User?, Never> {
        userSubject.eraseToAnyPublisher()
    }
    
    /// 最近一次已知用户缓存，用于同步 `getCurrentUser()` 返回。
    private var lastKnownUser: User?
    
    // 在初始化时启动一个监听任务，把 Supabase 的状态变化转发到 Combine Subject。
    init() {
        // 初始一次推送当前用户（如果可获得）
    _Concurrency.Task { [weak self] in
            guard let self else { return }
            if let supabaseUser = try? await self.client.auth.user() {
                let mapped = User(
                    uid: supabaseUser.id.uuidString,
                    email: supabaseUser.email,
                    displayName: supabaseUser.userMetadata["full_name"] as? String
                )
                self.lastKnownUser = mapped
                self.userSubject.send(mapped)
            } else {
                self.lastKnownUser = nil
                self.userSubject.send(nil)
            }
        }
        
        // 持续监听认证状态变化（异步序列）
    _Concurrency.Task { [weak self] in
            guard let self else { return }
            for await change in self.client.auth.authStateChanges {
                // `change` 通常为 (AuthChangeEvent, Session?) 元组
                let supabaseUser = change.session?.user
                let mapped: User? = supabaseUser.map {
                    User(
                        uid: $0.id.uuidString,
                        email: $0.email,
                        displayName: $0.userMetadata["full_name"] as? String
                    )
                }
                self.lastKnownUser = mapped
                self.userSubject.send(mapped)
            }
        }
    }
    
    // MARK: - Protocol Methods
    
    func signInWithApple() async throws -> User {
        print("🔍 SupabaseAuth: 开始Apple登录流程")
        
        #if os(iOS)
        guard let windowScene = await UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let topWindow = await windowScene.windows.first(where: { $0.isKeyWindow }) else {
            throw NSError(domain: "SupabaseAuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法找到顶层窗口用于Apple登录。"])
        }
        
        // 使用最新的 OAuth 登录 API（替代 signInWithIdP）
        try await client.auth.signInWithOAuth(provider: .apple)
        
        // 登录成功后，从当前会话中获取用户信息
        let supabaseUser = try await client.auth.user()
        
        print("✅ Supabase: Apple登录成功 - \(supabaseUser.id)")
        let mapped = User(
            uid: supabaseUser.id.uuidString,
            email: supabaseUser.email,
            displayName: supabaseUser.userMetadata["full_name"] as? String
        )
        self.lastKnownUser = mapped
        self.userSubject.send(mapped)
        return mapped
        #else
        // 为其他平台（如macOS）提供一个占位错误
        throw NSError(domain: "SupabaseAuthError", code: -99, userInfo: [NSLocalizedDescriptionKey: "此平台暂不支持Supabase Apple登录。"])
        #endif
    }
    
    func signOut() {
    _Concurrency.Task {
            do {
                try await client.auth.signOut()
                self.lastKnownUser = nil
                self.userSubject.send(nil)
                print("✅ Supabase: 用户已登出。")
            } catch {
                print("❌ Supabase: 登出失败 - \(error.localizedDescription)")
            }
        }
    }
    
    func getCurrentUser() -> User? {
        // 直接返回缓存，保证同步 API 可用。
        return lastKnownUser
    }
}

