import Foundation
import Combine
import CryptoKit // 用于创建加密安全的随机数 (nonce)
import AuthenticationServices // 用于处理Apple登录UI和凭证
#if canImport(UIKit)
import UIKit
#endif
import Firebase
import FirebaseAuth

/// 使用 Firebase Authentication 实现的真实认证服务。
class FirebaseAuthenticationService: AuthenticationService {
    
    // MARK: - Properties
    
    private let userSubject = PassthroughSubject<User?, Never>()
    
    var userPublisher: AnyPublisher<User?, Never> {
        userSubject.eraseToAnyPublisher()
    }
    
    private var handle: AuthStateDidChangeListenerHandle?
    
    // MARK: - Initializer & Deinitializer
    
    init() {
        self.handle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            let appUser = user.map { User(uid: $0.uid, email: $0.email, displayName: $0.displayName) }
            self?.userSubject.send(appUser)
        }
    }
    
    deinit {
        if let handle = handle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }
    
    // MARK: - Protocol Methods
    
    /// **修复：移除了不必要的 pre-check，直接发起登录流程。**
    /// 这是更标准、更简洁的做法。如果登录过程中出现任何问题（例如用户取消），
    /// 我们的 `startSignInWithAppleFlow` 方法会抛出错误，由调用方统一处理。
    func signInWithApple() async throws -> User {
        let appleIDCredential = try await startSignInWithAppleFlow()
        
        guard let appleIDToken = appleIDCredential.identityToken else {
            throw NSError(domain: "AppleSignInError", code: -2, userInfo: [NSLocalizedDescriptionKey: "无法获取Apple ID令牌"])
        }
        guard let tokenString = String(data: appleIDToken, encoding: .utf8) else {
            throw NSError(domain: "AppleSignInError", code: -3, userInfo: [NSLocalizedDescriptionKey: "令牌格式错误"])
        }
        
        let credential = OAuthProvider.appleCredential(
            withIDToken: tokenString,
            rawNonce: currentNonce,
            fullName: appleIDCredential.fullName
        )
        
        let authResult = try await Auth.auth().signIn(with: credential)
        let user = authResult.user
        
        print("✅ Firebase: Apple登录成功 - \(user.uid)")
        return User(uid: user.uid, email: user.email, displayName: user.displayName)
    }
    
    func signOut() {
        do {
            try Auth.auth().signOut()
            print("✅ Firebase: 用户已登出。")
        } catch {
            print("❌ Firebase: 登出失败 - \(error.localizedDescription)")
        }
    }
    
    func getCurrentUser() -> User? {
        guard let user = Auth.auth().currentUser else {
            return nil
        }
        return User(uid: user.uid, email: user.email, displayName: user.displayName)
    }
    
    // MARK: - Private Helper
    
    private var currentNonce: String?
    
    @MainActor
    private func startSignInWithAppleFlow() async throws -> ASAuthorizationAppleIDCredential {
        let nonce = randomNonceString()
        currentNonce = nonce
        
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(nonce)
        
        let appleSignInController = AppleSignInController(request: request)
        return try await appleSignInController.performSignIn()
    }
    
    private func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashedData = SHA256.hash(data: inputData)
        let hashString = hashedData.compactMap { String(format: "%02x", $0) }.joined()
        return hashString
    }
    
    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        let charset: [Character] = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        var remainingLength = length
        
        while remainingLength > 0 {
            let randoms: [UInt8] = (0..<16).map { _ in
                var random: UInt8 = 0
                let errorCode = SecRandomCopyBytes(kSecRandomDefault, 1, &random)
                if errorCode != errSecSuccess {
                    fatalError("Unable to generate random bytes. OSStatus \(errorCode)")
                }
                return random
            }
            randoms.forEach { random in
                if remainingLength == 0 { return }
                if random < charset.count {
                    result.append(charset[Int(random)])
                    remainingLength -= 1
                }
            }
        }
        return result
    }
}

@MainActor
private class AppleSignInController: NSObject, ASAuthorizationControllerDelegate {
    private let request: ASAuthorizationAppleIDRequest
    private var continuation: CheckedContinuation<ASAuthorizationAppleIDCredential, Error>?

    init(request: ASAuthorizationAppleIDRequest) {
        self.request = request
        super.init()
    }

    func performSignIn() async throws -> ASAuthorizationAppleIDCredential {
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            let controller = ASAuthorizationController(authorizationRequests: [request])
            controller.delegate = self
            #if canImport(UIKit)
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                controller.presentationContextProvider = windowScene
            }
            #endif
            controller.performRequests()
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            continuation?.resume(returning: appleIDCredential)
        } else {
            continuation?.resume(throwing: NSError(domain: "AppleSignInError", code: -4, userInfo: [NSLocalizedDescriptionKey: "无法获取Apple ID凭证"]))
        }
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        continuation?.resume(throwing: error)
    }
}

#if canImport(UIKit)
extension UIWindowScene: ASAuthorizationControllerPresentationContextProviding {
    public func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return self.keyWindow!
    }
}
#endif
