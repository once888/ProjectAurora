# 快速重命名速查卡 ⚡

**一条命令完成项目重命名！**

## 🚀 最快方式

```bash
# 1. 备份（推荐）
git add . && git commit -m "Before rename"

# 2. 执行重命名
./scripts/rename_project.sh ProjectAurora YourNewName

# 3. 验证
open YourNewName.xcodeproj
```

---

## 📝 完整命令格式

### 只改名称

```bash
./scripts/rename_project.sh <旧名称> <新名称>
```

### 同时改 Bundle ID

```bash
./scripts/rename_project.sh <旧名称> <新名称> <旧BundleID> <新BundleID>
```

---

## 💡 实际例子

```bash
# 例子 1：改成 Starboard
./scripts/rename_project.sh ProjectAurora Starboard

# 例子 2：改成 MyApp 并更新 Bundle ID
./scripts/rename_project.sh ProjectAurora MyApp \
  com.onceapps.ProjectAurora com.mycompany.MyApp
```

---

## ✅ 执行后检查清单

```bash
# 1. 查看改动
git status
git diff

# 2. 清理构建缓存
rm -rf ~/Library/Developer/Xcode/DerivedData/ProjectAurora-*

# 3. 打开项目
open YourNewName.xcodeproj

# 4. 在 Xcode 中
#    - Clean Build Folder (Shift+Cmd+K)
#    - Build (Cmd+B)
#    - Run Tests (Cmd+U)

# 5. 提交更改
git add .
git commit -m "Rename project to YourNewName"
```

---

## ⚠️ 注意事项

- ✅ 执行前确保代码已提交或 stash
- ✅ 新名称使用大驼峰（如 `MyAwesomeApp`）
- ✅ 如果改了 Bundle ID，记得更新 Firebase 配置
- ✅ 检查 Xcode 中的 Scheme 名称是否正确

---

## 🆘 出问题了？

```bash
# 回滚所有更改
git checkout .
git clean -fd

# 或回到上一个提交
git reset --hard HEAD~1
```

---

**详细说明请查看 `RENAME_GUIDE.md` 📖**
