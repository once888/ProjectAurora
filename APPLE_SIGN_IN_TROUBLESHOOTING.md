# Apple Sign In 问题排查指南

## 常见错误及解决方案

### 错误 1000: Authorization failed
**错误信息**: `The operation couldn't be completed. (com.apple.AuthenticationServices.AuthorizationError error 1000.)`

**原因**: Apple Sign In 功能未正确配置或 Bundle ID 不匹配

**解决方案**:
1. 确保在 Xcode 项目中启用了 Apple Sign In 功能
2. 检查 Bundle Identifier 是否与 Apple Developer 账户中的配置一致
3. 确保 entitlements 文件包含正确的配置

### 错误 -7026: AKAuthenticationError
**错误信息**: `Error Domain=AKAuthenticationError Code=-7026 "(null)"`

**原因**: Bundle ID 配置问题或 Apple Developer 账户设置问题

**解决方案**:
1. 检查 Bundle Identifier 是否正确
2. 在 Apple Developer 账户中确认 App ID 配置
3. 确保启用了 Apple Sign In 功能

## 配置检查清单

### 1. Xcode 项目配置
- [ ] 在 Signing & Capabilities 中添加 Apple Sign In 功能
- [ ] Bundle Identifier 设置正确
- [ ] Team 选择正确

### 2. Entitlements 文件
确保 `ProjectAurora.entitlements` 包含：
```xml
<key>com.apple.developer.applesignin</key>
<array>
    <string>Default</string>
</array>
```

### 3. Apple Developer 账户
- [ ] 在 App ID 中启用 Apple Sign In
- [ ] 配置正确的 Bundle ID
- [ ] 确保证书和配置文件是最新的

### 4. 代码配置
- [ ] 使用正确的 ASAuthorizationController
- [ ] 实现正确的 presentation context
- [ ] 处理所有必要的错误情况

## 调试步骤

1. 运行应用并尝试 Apple 登录
2. 查看控制台输出的调试信息
3. 根据错误代码查找对应的解决方案
4. 检查网络连接和 Apple 服务状态

## 测试建议

- 在真机上测试（模拟器可能有限制）
- 使用不同的 Apple ID 账户测试
- 确保设备已登录 iCloud 账户
- 检查设备的 iOS 版本是否支持 Apple Sign In

## 联系支持

如果问题仍然存在，请：
1. 收集完整的错误日志
2. 提供设备信息和 iOS 版本
3. 描述具体的操作步骤
4. 提供项目配置文件截图 