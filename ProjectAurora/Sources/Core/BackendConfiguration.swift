import Foundation

/// `BackendConfiguration` 是整个应用的后端服务“总开关”。
///
/// 通过修改 `current` 属性，我们可以轻松地在不同的后端服务（如Firebase和Supabase）之间
/// 进行切换，而无需改动任何业务逻辑代码。这是我们实现“后端无关”架构的核心。
enum BackendConfiguration {
    
    /// 定义了所有可用的后端服务类型。
    enum BackendType {
        case firebase
        case supabase
        // 未来可以添加更多，例如 .custom, .appwrite 等
    }
    
    // =======================================================
    // MARK: - 全局总开关 (Master Switch)
    // 这是您唯一需要修改的地方，用来选择当前使用的后端服务。
    // =======================================================
    static let current: BackendType = .supabase // <-- 在这里切换 .firebase 或 .supabase
    
    
    // MARK: - Supabase 配置
    // 请将您从Supabase官网获取到的信息填入此处。
    struct Supabase {
        static let url = URL(string: "https://qnydxtkjuhnqvnmphyqw.supabase.co")! // 替换成您的 Supabase URL
        static let anonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFueWR4dGtqdWhucXZubXBoeXF3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTUwNTcwNjcsImV4cCI6MjA3MDYzMzA2N30.6shfnNY4hWx32egXpUTvyN7yJpCkGl3HotWqYDahdNE"   // 替换成您的 Supabase anon key
    }
    
    // Firebase 的配置由 GoogleService-Info.plist 文件管理，所以这里不需要额外信息。
}
