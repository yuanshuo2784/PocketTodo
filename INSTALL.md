# 装进 iPhone 全流程（Windows / 无 Mac 版）

前提：**iPhone 是 iOS 17 或更高**。低于 17 见文末「系统太老怎么办」。

---

## 第 0 步：先拿到 ipa

### 0-1 建 GitHub 仓库

在这台 Windows 上打开 PowerShell：

```powershell
cd D:\AI\deepseekgongzuoqu\PocketTodo
git init
git add .
git commit -m "init PocketTodo"
git branch -M main
```

然后去 github.com 新建一个 **Private** 仓库（不要勾选 README/gitignore），复制它给你的地址，回 PowerShell：

```powershell
git remote add origin https://github.com/你的用户名/PocketTodo.git
git push -u origin main
```

> 首次 push 会弹浏览器要你登录 GitHub，照做即可。

### 0-2 等 Actions 出包

推上去之后，仓库页面点 **Actions** 标签 → 应该看到 `build-ipa` 正在跑（约 5–8 分钟）。

跑完点进那次运行，页面底部 **Artifacts** → 下载 `PocketTodo-unsigned-ipa`（是个 zip）。

解压得到 **PocketTodo-unsigned.ipa**，这就是要装的东西。

> 如果 Actions 没自动触发：Actions 页面点 `build-ipa` → 右边 `Run workflow` 手动跑一次。

---

## 第 1 步：装 iTunes（必须）

去 apple.com.cn/itunes 下 **Windows 版**（微软商店那个版本不行，Sideloadly 认不到设备）。

装完打开 iTunes，插上 iPhone：

- 手机上弹「要信任此电脑吗」→ **信任** → 输入锁屏密码
- iTunes 左上角能看到你的设备图标 = 成功

---

## 第 2 步：装 Sideloadly 并重签

去 **sideloadly.io** 下载 Windows 版，安装打开。

1. iPhone 用数据线连着电脑
2. 把 **PocketTodo-unsigned.ipa** 拖进 Sideloadly 的 `IPA` 框
3. `Apple ID` 填你的 Apple ID 邮箱（免费账号就行，不用开发者账号）
4. `Password` 填密码 —— 如果开了双重认证，这里填的是 **App 专用密码**：
   去 appleid.apple.com → 登录 → 「登录与安全」→「App 专用密码」→ 生成一个 16 位密码，填进来
5. 点 **Start**，等进度条走完（1–3 分钟）

期间手机会弹「正在安装」，别拔线。

---

## 第 3 步：手机上放行（不做这步打不开 App）

**3-1 信任开发者**
设置 → 通用 → **VPN与设备管理** → 点你的 Apple ID → **信任**

**3-2 打开开发者模式**（iOS 16 以后必须）
设置 → 隐私与安全性 → 拉到底 → **开发者模式** → 打开 → 输密码 → **重启手机**
重启后还会弹一次确认，点「打开」。

做完这两步，桌面上的 **PocketTodo** 就能点开了。

---

## 第 4 步：7 天后续签

免费 Apple ID 签的 App **7 天后会打不开**（点开闪退或提示需要验证）。

续签方法：手机连电脑 → 打开 Sideloadly → 重新拖 ipa → 再点 Start，覆盖安装，**数据不丢**（数据在 App 容器里，重签不删）。

想要省事就装 **AltStore**：
1. 电脑装 [iTunes + iCloud for Windows] + AltServer
2. 手机和电脑连**同一个 WiFi**
3. 电脑托盘 AltServer 图标 → Install AltStore → 选你的设备 → 填 Apple ID
4. 手机上打开 AltStore，用 Sideloadly 同样的方式导入 ipa
5. 之后手机连同一 WiFi 且 AltServer 在跑，会自动后台续签，不用手动

彻底免续签：买 99 美元/年的开发者账号，签一次管一年。

---

## 系统太老怎么办（iOS 16 及以下）

改 `project.yml`：

```yaml
options:
  deploymentTarget:
    iOS: "16.0"    # 或 15.0
```

然后检查两处 API 兼容性：

| API | 最低版本 | 老系统的替代 |
|---|---|---|
| `ContentUnavailableView` | iOS 17 | 换成 `VStack + Image + Text` |
| `.searchable` | iOS 15 ✅ | 不用改 |
| `.topBarLeading/.topBarTrailing` | iOS 17 | 换成 `.navigationBarLeading/.navigationBarTrailing` |
| `TextField(axis:)` | iOS 16 | 改成单行 `TextField` |

改完 push 上去，Actions 会重新出包。

---

## 卡住了对照表

| 现象 | 原因 | 处理 |
|---|---|---|
| Sideloadly 看不到设备 | iTunes 是商店版 / 没信任 | 换官网版 iTunes，重新信任 |
| 报 `Provision.cpp:81` 类错误 | 密码错 / 双重认证 | 用 App 专用密码 |
| 装完点开闪退 | 没信任描述文件 | 设置→通用→VPN与设备管理→信任 |
| 提示「开发者模式未开启」 | iOS 16+ 要求 | 设置→隐私与安全性→开发者模式 |
| 提示「无法验证 App」 | Apple 服务器抽风 | 换网络重签一次 |
| 7 天后打不开 | 免费证书过期 | 重签（数据不丢） |
| 一个 Apple ID 装不上第二个 | 免费账号限 3 个 App | 删掉旧的，或换 ID |
