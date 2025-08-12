import Foundation
import Combine

/// 定义了管理引导页完成状态的服务必须遵守的合同。
protocol OnboardingStatusService {
    /// 一个发布者，当完成状态改变时发出通知。
    var hasCompletedOnboardingPublisher: AnyPublisher<Bool, Never> { get }
    
    /// 检查用户是否已经完成了引导页。
    var hasCompletedOnboarding: Bool { get }
    
    /// 将引导页标记为已完成。
    func markAsCompleted()
}
