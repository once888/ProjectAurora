import Foundation
import Combine

/// 使用 `UserDefaults` 来持久化存储引导页完成状态的服务实现。
class UserDefaultsOnboardingStatusService: OnboardingStatusService {
    
    // 使用一个私有的 PassthroughSubject 来手动触发状态更新。
    private let statusSubject = PassthroughSubject<Bool, Never>()
    
    // 实现协议要求，将 subject 转换为一个标准的 AnyPublisher。
    var hasCompletedOnboardingPublisher: AnyPublisher<Bool, Never> {
        statusSubject.eraseToAnyPublisher()
    }
    
    /// 用于在 UserDefaults 中存储状态的键。
    private let userDefaultsKey = "hasCompletedOnboarding"
    
    /// 从 UserDefaults 读取当前状态。
    var hasCompletedOnboarding: Bool {
        UserDefaults.standard.bool(forKey: userDefaultsKey)
    }
    
    /// 将状态写入 UserDefaults，并通知所有订阅者。
    func markAsCompleted() {
        UserDefaults.standard.set(true, forKey: userDefaultsKey)
        statusSubject.send(true)
        print("✅ Onboarding: 状态已标记为完成并保存到 UserDefaults。")
    }
}
