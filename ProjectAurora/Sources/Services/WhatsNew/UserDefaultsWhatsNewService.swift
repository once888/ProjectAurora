import Foundation

/// 使用 `UserDefaults` 来持久化存储“What's New”展示状态的服务实现。
class UserDefaultsWhatsNewService: WhatsNewService {
    
    /// 用于在 UserDefaults 中存储版本号的键。
    private let userDefaultsKey = "lastSeenAppVersion"
    
    /// 获取当前应用的版本号字符串（例如 "1.0.0"）。
    private var currentAppVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.0.1"
    }
    
    var shouldShowWhatsNew: Bool {
        // 从UserDefaults中获取上次看过的版本号
        let lastSeenVersion = UserDefaults.standard.string(forKey: userDefaultsKey)
        
        // 如果上次看过的版本号与当前版本号不同，则应该显示
        let shouldShow = currentAppVersion != lastSeenVersion
        print("ℹ️ WhatsNewService: 当前版本: \(currentAppVersion), 上次查看版本: \(lastSeenVersion ?? "N/A"). 是否显示: \(shouldShow)")
        return shouldShow
    }
    
    func markCurrentVersionAsSeen() {
        // 将当前版本号存入UserDefaults
        UserDefaults.standard.set(currentAppVersion, forKey: userDefaultsKey)
        print("✅ WhatsNewService: 已将当前版本 \(currentAppVersion) 标记为已查看。")
    }
}
