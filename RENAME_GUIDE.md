# 项目重命名指南 🚀

本指南帮助你快速、安全地将 `ProjectAurora` 重命名为你的新项目名称。

## 📋 准备工作

### 1. 确定新名称

在开始之前，准备好以下信息：

- **新项目名称**（代码中使用）：例如 `Starboard`、`MyAwesomeApp`
- **新 Bundle ID**（可选）：例如 `com.yourcompany.Starboard`

> ⚠️ **重要提示**：项目名称应遵循 Swift 命名规范（大驼峰，不含空格或特殊字符）

### 2. 备份当前代码

```bash
# 确保所有更改已提交
git status

# 如果有未提交的更改，先提交或暂存
git add .
git commit -m "Backup before renaming project"

# 或者创建一个备份分支
git checkout -b backup-before-rename
git checkout main
```

## 🔧 执行重命名

### 方式一：只改项目名称（推荐新手）

```bash
./scripts/rename_project.sh ProjectAurora YourNewName
```

**示例：**

```bash
./scripts/rename_project.sh ProjectAurora Starboard
```

这会替换所有代码、配置文件和文件名中的 `ProjectAurora`，但**不修改 Bundle ID**。

---

### 方式二：同时修改项目名称和 Bundle ID

```bash
./scripts/rename_project.sh ProjectAurora YourNewName com.onceapps.ProjectAurora com.yourcompany.YourNewName
```

**示例：**

```bash
./scripts/rename_project.sh ProjectAurora Starboard com.onceapps.ProjectAurora com.mycompany.Starboard
```

这会同时：

- 将 `ProjectAurora` 替换为 `Starboard`
- 将 Bundle ID 从 `com.onceapps.ProjectAurora` 改为 `com.mycompany.Starboard`

---

## 📝 脚本会做什么

脚本执行时会自动：

1. ✅ **替换文本内容**

   - Swift 源码文件（`.swift`）
   - 配置文件（`.plist`、`.entitlements`、`.json`）
   - Xcode 工程文件（`.pbxproj`、`.xcscheme`）
   - 文档文件（`.md`）

2. ✅ **重命名文件和文件夹**

   - `ProjectAurora/` → `YourNewName/`
   - `ProjectAurora.xcodeproj` → `YourNewName.xcodeproj`
   - `ProjectAuroraTests/` → `YourNewNameTests/`
   - `ProjectAuroraUITests/` → `YourNewNameUITests/`
   - `ProjectAuroraApp.swift` → `YourNewNameApp.swift`
   - `ProjectAurora.entitlements` → `YourNewName.entitlements`

3. ⏭️ **自动跳过**
   - `.git/` 目录
   - `DerivedData/` 构建缓存
   - `xcuserdata/` 用户数据
   - `build/` 构建产物
   - `scripts/` 脚本本身

---

## ✅ 验证和完善

### 1. 检查修改内容

```bash
# 查看所有被修改的文件
git status

# 查看具体的修改内容
git diff
```

### 2. 在 Xcode 中验证

打开重命名后的项目：

```bash
open YourNewName.xcodeproj
```

**需要检查的项目：**

- [ ] 项目名称是否正确显示
- [ ] Scheme 名称（Product > Scheme > Manage Schemes）
- [ ] Target 设置中的 Bundle Identifier
- [ ] Signing & Capabilities 设置
- [ ] 所有 Build Phases 引用正常

**如果 Scheme 名称没有自动更新：**

1. 在 Xcode 中选择 `Product > Scheme > Manage Schemes...`
2. 双击现有 scheme 进行编辑，更改名称
3. 或删除旧 scheme，创建新的

### 3. 清理并构建

```bash
# 清理旧的构建缓存
rm -rf ~/Library/Developer/Xcode/DerivedData/ProjectAurora-*

# 在 Xcode 中执行 Clean Build Folder（Shift+Cmd+K）
# 然后构建项目（Cmd+B）
```

或者使用命令行：

```bash
xcodebuild clean -project YourNewName.xcodeproj -scheme YourNewName
xcodebuild build -project YourNewName.xcodeproj -scheme YourNewName
```

### 4. 运行测试

```bash
# 在 Xcode 中运行测试（Cmd+U）
# 或使用命令行
xcodebuild test -project YourNewName.xcodeproj -scheme YourNewName -destination 'platform=iOS Simulator,name=iPhone 15'
```

---

## 🔥 更新第三方服务

如果你修改了 Bundle ID，需要更新以下服务配置：

### Firebase

1. 登录 [Firebase Console](https://console.firebase.google.com/)
2. 选择你的项目
3. 前往 Project Settings > General
4. 更新 iOS 应用的 Bundle ID
5. 下载新的 `GoogleService-Info.plist` 并替换项目中的文件

### 其他服务

- **Apple Developer Center**: 更新 App ID 和 Provisioning Profiles
- **App Store Connect**: 创建新的 App 记录（如果是新应用）
- **分析服务**（如 Analytics、Crashlytics）: 更新应用标识符
- **推送通知证书**: 可能需要重新生成

---

## 🐛 常见问题

### Q: 脚本运行后编译失败？

**A**: 常见原因：

1. 清理 DerivedData：`rm -rf ~/Library/Developer/Xcode/DerivedData/*`
2. 在 Xcode 中执行 Clean Build Folder (Shift+Cmd+K)
3. 检查 scheme 是否正确设置
4. 确认所有文件引用在 Xcode 中显示为正常（非红色）

### Q: 某些文件没有被替换？

**A**: 脚本会跳过 `.git`、`DerivedData` 等目录。如果有自定义目录需要处理，可以：

```bash
# 手动在特定文件中替换
sed -i '' 's/ProjectAurora/YourNewName/g' path/to/your/file
```

### Q: Bundle ID 更新后 Firebase 无法连接？

**A**: 确保：

1. 下载了新的 `GoogleService-Info.plist`
2. Bundle ID 在 Xcode 和 Firebase Console 中完全一致
3. 重新安装应用（删除旧应用后重新运行）

### Q: 想要回滚更改？

**A**:

```bash
# 如果还未提交
git checkout .
git clean -fd

# 如果已提交，回退到上一个提交
git reset --hard HEAD~1

# 或切回备份分支
git checkout backup-before-rename
```

---

## 📦 重命名后的清单

完成重命名后，确认以下事项：

- [ ] 项目在 Xcode 中可以正常打开
- [ ] Clean Build 成功（无编译错误）
- [ ] 所有单元测试通过
- [ ] UI 测试通过（如果有）
- [ ] 应用可以在模拟器/真机上运行
- [ ] 签名配置正确
- [ ] 第三方服务（Firebase 等）连接正常
- [ ] Git 提交所有更改
- [ ] 更新 README.md 中的项目名称
- [ ] 更新 App Store 相关资料（如果适用）

---

## 💡 提示

### 最佳实践

1. **先在测试分支执行**：创建一个测试分支进行重命名，验证无误后再合并到主分支
2. **逐步验证**：每次改动后立即检查，不要一次性改太多
3. **保留文档**：在 README.md 中更新项目名称和相关说明
4. **团队协作**：如果是团队项目，提前通知其他成员，避免冲突

### 性能优化

如果项目很大，可以先手动重命名最重要的文件，然后再运行脚本处理剩余文件。

---

## 🆘 需要帮助？

如果遇到问题：

1. 检查 `git status` 和 `git diff` 确认更改范围
2. 查看 Xcode 的 Build 日志定位具体错误
3. 参考本文档的"常见问题"部分
4. 回滚到备份状态，重新执行步骤

---

**祝重命名顺利！🎉**
