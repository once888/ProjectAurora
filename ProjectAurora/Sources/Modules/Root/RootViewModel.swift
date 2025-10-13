import Foundation
import Combine


/// `RootViewModel` 是应用程序根视图的业务逻辑核心。
///
/// 它负责：
/// 1. 监听认证状态的变化。
/// 2. 提供登录和登出的方法。
/// 3. 向视图暴露当前的认证状态，以便视图可以决定显示哪个界面（例如，登录页或主页）。
@MainActor
class RootViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    /// 向视图暴露当前用户是否已认证。
    /// 当这个值改变时，所有观察此对象的视图都会自动刷新。
    @Published var isAuthenticated: Bool = false
    
    /// 显示给用户的当前用户名，如果已登录。
    @Published var userDisplayName: String = "访客"

    /// 当前模板偏好。
    @Published private(set) var templatePreference: UserTemplatePreference?

    /// 当前模板元数据，用于驱动首页等模块。
    @Published private(set) var activeTemplatePack: TemplatePack?
    
    // MARK: - Private Properties
    
    /// 对认证服务的引用。注意，我们引用的是协议 `AuthenticationService`，
    /// 而不是任何具体的实现。这就是依赖注入和协议编程的威力！
    private let authService: AuthenticationService
    private let templatePreferenceService: TemplatePreferenceService
    private let templateRepository: TemplatePackRepository
    
    /// 用于存储 Combine 订阅的集合，以便在需要时取消它们。
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initializer
    
    /// 使用依赖注入的方式初始化 ViewModel。
    /// - Parameter authService: 一个遵循 `AuthenticationService` 协议的对象。
    init(
        authService: AuthenticationService,
        templatePreferenceService: TemplatePreferenceService,
        templateRepository: TemplatePackRepository
    ) {
        self.authService = authService
        self.templatePreferenceService = templatePreferenceService
        self.templateRepository = templateRepository
        
        // 设置订阅，监听来自认证服务的用户状态变化
        subscribeToAuthChanges()
        subscribeToTemplatePreferenceChanges()

        self.templatePreference = templatePreferenceService.currentPreference
        if let preference = templatePreference {
            self.activeTemplatePack = templateRepository.template(for: preference.selectedTemplate)
        }
    }
    
    // MARK: - Public Methods
    
    /// 调用认证服务来执行 Apple 登录流程。
    func signIn() {
    _Concurrency.Task {
            do {
                let user = try await authService.signInWithApple()
                print("✅ RootViewModel: 登录成功 - \(user.uid)")
            } catch {
                print("❌ RootViewModel: 登录失败 - \(error.localizedDescription)")
            }
        }
    }
    
    /// 调用认证服务来执行登出流程。
    func signOut() {
        authService.signOut()
    }
    
    // MARK: - Private Methods
    
    /// 订阅 `authService` 的 `userPublisher` 来接收认证状态的更新。
    ///
    /// 这是响应式编程的正确实践。ViewModel 不再关心 Service 的内部实现，
    /// 只需订阅其公开的、标准化的数据流即可。
    private func subscribeToAuthChanges() {
        authService.userPublisher
            .receive(on: DispatchQueue.main) // 确保在主线程更新UI
            .sink { [weak self] user in
                guard let self = self else { return }
                
                // 根据接收到的 user 对象更新已发布的属性
                self.isAuthenticated = user != nil
                self.userDisplayName = user?.displayName ?? "访客"
                
                print("🔄 RootViewModel: 认证状态已更新 -> \(self.isAuthenticated)")
            }
            .store(in: &cancellables)
    }

    private func subscribeToTemplatePreferenceChanges() {
        templatePreferenceService.preferencePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] preference in
                guard let self = self else { return }
                self.templatePreference = preference
                if let template = preference?.selectedTemplate {
                    self.activeTemplatePack = self.templateRepository.template(for: template)
                } else {
                    self.activeTemplatePack = nil
                }
            }
            .store(in: &cancellables)
    }
}
