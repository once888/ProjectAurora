# iOS 前端模板，Project Aurora — Dev Diary Edition (SwiftUI)

一套可直接上手的开发者日记应用模板：基于 SwiftUI + Combine + MVVM，内置多模块架构、主题系统（浅色/深色/跟随系统）、引导页、"What's New"、设置页、付费墙和可替换的服务层（认证、变现、配置）。帮助你快速搭建离线本地的 Dev Diary，专注记录灵感与卡点，而非脚手架。

> 💡 **快速重命名**：使用 `./scripts/rename_project.sh` 一键将项目改为你的应用名称，详见 [QUICK_RENAME.md](QUICK_RENAME.md) 或 [RENAME_GUIDE.md](RENAME_GUIDE.md)。

## 特性总览（开箱即用）

- 主题与外观：跟随系统、浅色、深色三种模式，可在设置页手动切换。
- 现代架构：SwiftUI + Combine + MVVM，协议驱动的依赖注入，可替换服务实现。
- 启动流程：引导页（Onboarding）与 “What's New” 版本更新说明自动编排。
- 模板向导：三步完成 Dev Diary 配置，选定品牌主题、记录风格与提醒时间。
- 根视图与导航：`TabView` 三分区（首页 / 发现 / 我的），动画切换与状态联动。
- 认证与账户：封装 `AuthenticationService` 协议，提供 Firebase 实现与 Mock。
- 变现与付费墙：封装 `MonetizationService` 协议，内置付费墙 UI 与 Mock 流程（购买/恢复/序列号兑换）。
- 设置中心：账户信息、订阅状态、外观切换、模板偏好总览与重置入口。
- 主题引擎：集中式 `Theme`（颜色/字体/间距/圆角），已改用系统语义色适配深浅色。
- 可测试性：服务与视图模型解耦，便于单元测试与替换实现。
- 分析事件：协议驱动的 `AnalyticsService`，默认 Console 实现，覆盖模板选择与主页互动。

## 目录结构

主工程与源码

```
ProjectAurora/
├─ ProjectAurora/                    # Xcode app target 入口
│  ├─ ProjectAuroraApp.swift         # App 主入口，依赖注入与顶层路由
│  ├─ Assets.xcassets                # App 资源
│  └─ Sources/
│     ├─ Modules/                    # 功能模块（App/Root/Onboarding/Settings/Paywall/WhatsNew/TemplateWizard 等）
│     ├─ Services/                   # 服务层（Authentication/Monetization/WhatsNew 等）
│     ├─ Core/                       # 协议、配置、通用模型
│     ├─ Theme/                      # 主题系统（Theme.swift）
│     └─ Utilities/                  # 通用工具（如颜色扩展）
├─ ProjectAuroraTests/               # 单元测试
└─ ProjectAuroraUITests/             # UI 测试
```

## 快速开始

- 环境需求：Xcode 15+，iOS 17+ 模拟器或设备。
- 打开工程：`open ProjectAurora/ProjectAurora.xcodeproj`
- 运行到模拟器：选择 `ProjectAurora` scheme，任意 iOS 模拟器，点击 Run。

命令行构建与测试

```
xcodebuild -project ProjectAurora/ProjectAurora.xcodeproj -scheme ProjectAurora build
xcodebuild -project ProjectAurora/ProjectAurora.xcodeproj -scheme ProjectAurora -destination 'platform=iOS Simulator,name=iPhone 15' test
```

## 核心模块

- App：`AppView` + `AppViewModel` 负责应用启动编排：Onboarding → Template Wizard → What's New → Root。
- Root：`RootView` + `RootViewModel` 管理 Tab 导航、用户登录状态、展示付费墙与设置页。
- Onboarding：数据驱动的引导页，支持自定义页面与动画切换。
- WhatsNew：版本更新说明页，集中展示本版亮点，完成后进入主流程。
- Settings：设置中心（账户信息、订阅状态、外观切换、政策链接）。
- Paywall：付费墙 UI（方案卡片、限时优惠、主 CTA、恢复购买、序列号兑换）。
- TemplateWizard：三步引导配置 Dev Diary 模板，自定义品牌主题与记录风格。
- Home：提供轻量闪记、情绪洞察与标签聚合的日记首页，并展示品牌主题色。

## 模板向导与模板包

- 首次完成 Onboarding 后会进入 Template Wizard：挑选 Dev Diary 变体 → 配置品牌主题与提醒 → 确认示例内容。
- 选择结果会生成 `UserTemplatePreference`，通过 `TemplatePreferenceService`（默认实现：`UserDefaultsTemplatePreferenceService`）持久化。
- 模板列表由 `TemplatePackRepository` 提供（示例实现：`StaticTemplatePackRepository`），当前内置 Dev Diary，可扩展为远端配置。
- 主界面（Home / Explore / Settings）会订阅模板偏好，动态切换日记体验；设置页支持一键重置并重新进入向导。
- 关键用户行为（模板选择、重置、主页互动）通过 `AnalyticsService` 记录，默认 Console 输出，易于替换为真实埋点平台。

## 服务与协议

- AuthenticationService（认证）
  - 协议：`userPublisher`、`signInWithApple()`、`signOut()`、`getCurrentUser()`
  - 实现：`FirebaseAuthenticationService`（生产）、`MockAuthenticationService`（开发/测试）
- MonetizationService（变现）
  - 协议：`subscriptionStatusPublisher`、`fetchProducts()`、`purchase(product:)`、`restorePurchases()`、`redeem(serialCode:)`
  - 实现：`MockMonetizationService`（示例与本地开发）
- TemplatePreferenceService（模板偏好持久化）
  - 协议：`loadPreference()`、`savePreference(_:)`、`resetPreference()`
  - 实现：`UserDefaultsTemplatePreferenceService`（生产/示例）、Mock（测试）
- TemplatePackRepository（模板内容源）
  - 协议：`availablePacks()`、`pack(for:)`
  - 实现：`StaticTemplatePackRepository`（内置示例，可替换为网络/远端配置）
- AnalyticsService（埋点）
  - 协议：`log(event:name:metadata:)`
  - 实现：`ConsoleAnalyticsService`（默认），可扩展接入 Firebase Analytics、Mixpanel 等
- WhatsNew / Onboarding 状态
  - `UserDefaultsWhatsNewService`、`UserDefaultsOnboardingStatusService`
- 后端配置
  - `Core/BackendConfiguration.swift`：集中切换/管理后端目标（示例含 Firebase / Supabase）。

所有服务通过协议注入到 ViewModel，便于替换与测试。

## 主题与外观

- 主题模式：`ThemeMode`（`system` / `light` / `dark`）。
  - 全局应用：`ProjectAuroraApp.swift` 使用 `@AppStorage("themeMode")` 读取并 `.preferredColorScheme(...)`。
  - 手动切换：设置页 → 外观 → 分段控制（跟随系统 / 浅色 / 深色）。
- 主题引擎：`Theme.Colors` 改为系统语义色（`systemBackground`、`label`、`secondaryLabel`），自动适配深浅色。
- 字体/间距/圆角：集中于 `Theme.Fonts`、`Theme.Spacing`、`Theme.Radii`，全局复用，保持一致性。

## 运行流程与导航

- AppViewModel 决定初始路径：
  - 未完成 Onboarding → 展示引导页；
  - 首次完成 Onboarding 且未设置模板 → 展示 Template Wizard；
  - 完成向导后且有新版本内容 → 展示 “What's New”；
  - 否则进入 Root（Tab 导航）。
- RootView 提供三大分区：
  - 首页：欢迎区、用户信息、升级入口（弹出付费墙）。
  - 发现：示例页（可替换为真实功能）。
  - 我的：登录/登出、个人信息、进入设置页。

## 构建、测试与开发

- Xcode 打开：`open ProjectAurora/ProjectAurora.xcodeproj`
- 构建：`xcodebuild -project ProjectAurora/ProjectAurora.xcodeproj -scheme ProjectAurora build`
- 测试：`xcodebuild -project ProjectAurora/ProjectAurora.xcodeproj -scheme ProjectAurora -destination 'platform=iOS Simulator,name=iPhone 15' test`

测试建议

- 框架：XCTest。单元测试放在 `ProjectAuroraTests`，UI 测试放在 `ProjectAuroraUITests`。
- 首选测试视图模型与服务层；UI 测试保持小而稳。

## 配置与安全

- 机密与密钥：不要提交到仓库。使用 Xcode 配置文件或环境变量管理。
- 后端配置：`Core/BackendConfiguration.swift` 管理后端目标与端点；生产与测试用 Mock 分离。
- Firebase：通过 `GoogleService-Info.plist` 配置。
- Apple 登录：如遇问题请参考 `APPLE_SIGN_IN_TROUBLESHOOTING.md`。

## 提交与 PR 规范

- 提交信息：Conventional Commits（`feat:` / `fix:` / `chore:` / `docs:` / `refactor:`），可带 scope：`feat(settings): add theme toggle`。
- PR 要求：
  - 概述变更，UI 改动附截图；
  - 关联 issue；
  - 覆盖测试说明；
  - 变更聚焦且小步提交，必要时更新文档。

## 可扩展方向

- 将 `MonetizationService` 切换到 StoreKit2 / RevenueCat。
- 丰富 `AuthenticationService`（邮箱密码、匿名登录等）。
- 引入遥测与 A/B 测试，驱动产品增长。
- 新增更多主题皮肤与可定制 Design Tokens。

---

如需查看或修改“外观”切换，可访问：

- `Sources/Modules/Settings/SettingsView.swift`（设置页切换 UI）
- `ProjectAuroraApp.swift`（全局 `.preferredColorScheme` 应用）
- `Sources/Theme/Theme.swift`（主题模式与语义颜色）

欢迎基于本模板快速启动你的下一款应用！
