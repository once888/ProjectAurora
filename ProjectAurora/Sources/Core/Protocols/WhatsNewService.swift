import Foundation

/// 定义了管理“版本新特性”展示逻辑的服务必须遵守的合同。
protocol WhatsNewService {
    
    /// 检查是否应该为当前的应用版本显示“What's New”界面。
    ///
    /// 这个计算属性会比较当前App的版本号和已保存在本地的“最后展示过的版本号”。
    /// 如果当前版本号较新，则返回`true`。
    var shouldShowWhatsNew: Bool { get }
    
    /// 将当前应用版本标记为“已展示”。
    ///
    /// 调用此方法后，`shouldShowWhatsNew`在当前版本下将返回`false`，
    /// 直到用户更新到一个新的App版本。
    func markCurrentVersionAsSeen()
}
