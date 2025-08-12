import Foundation
import Combine

// MARK: - User Model
/// Represents a user in the system.
struct User {
    let uid: String
    let email: String?
    var displayName: String?
}

// MARK: - Authentication Service Protocol
/// Defines the contract for any authentication service.
protocol AuthenticationService {
    /// 一个发布者，每当认证状态改变时，它会发出新的用户状态。
    /// 这是 ViewModel 监听用户变化的唯一、标准方式。
    var userPublisher: AnyPublisher<User?, Never> { get }
    
    func signInWithApple() async throws -> User
    func signOut()
    func getCurrentUser() -> User?
}
