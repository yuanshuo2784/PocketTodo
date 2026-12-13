# PocketTodo

一个只给自己用的 iOS 待办 App：SwiftUI + 本地 JSON 存储 + 到期提醒。不联网、无账号、无第三方依赖，iOS 17+。

## 功能

- 分桶列表：已逾期 / 今天 / 本周 / 以后 / 没定日子
- 新建、编辑、右滑删除、点击圆圈勾选
- 优先级（低 / 普通 / 重要），逾期时间标红
- 到期前 5 分钟本地通知（首次使用会申请通知权限）
- 顶部汇总：未完成数 / 今天到期 / 完成率
- 搜索标题与备注；已完成区可折叠
- 设置页：清除已完成、导出 JSON（走系统分享）

## 目录

    PocketTodo/
    ├── PocketTodo/
    │   ├── PocketTodoApp.swift
    │   ├── Info.plist
    │   ├── Models/TodoItem.swift
    │   ├── Store/TodoStore.swift
    │   ├── Support/ReminderScheduler.swift
    │   └── Views/ContentView.swift
    │       Views/TodoEditorView.swift
    │       Views/SettingsView.swift
    ├── project.yml
    ├── .github/workflows/build.yml
    └── README.md

## 路线 A：有 Mac

    brew install xcodegen
    cd PocketTodo
    xcodegen generate
    open PocketTodo.xcodeproj

Xcode 里选上你的 Signing Team（免费 Apple ID 就行），插上 iPhone 直接 Run。
免费签名 7 天过期 —— 用 AltStore / SideStore 续签，或者上 99 美元的开发者账号。

## 路线 B：没有 Mac（GitHub Actions 出 unsigned ipa）

1. 把 `PocketTodo` 目录推到一个 GitHub 私有仓库，默认分支 `main`；
2. Actions 会自动跑 `.github/workflows/build.yml`，产物是 artifact `PocketTodo-unsigned-ipa`；
3. 下载 `PocketTodo-unsigned.ipa`，用 AltStore（Windows 版）/ SideStore / Sideloadly 用自己的 Apple ID 重签后装进 iPhone。

Windows 上整条链路：装 iTunes + iCloud（AltServer 依赖）→ AltStore 打补丁 → 手机信任证书 → 安装。

## 常见改动

- 改包名：`project.yml` 里的 `PRODUCT_BUNDLE_IDENTIFIER`。
- 改提醒提前量：`ContentView` 里 `ReminderScheduler.schedule(for:minutesBefore: 5)`。
- 加云同步：把 `TodoStore` 的 `persist/load` 换成 SwiftData 或 CloudKit，视图层不用动。
- 加桌面小组件：新建 Widget Extension，读取同一份 `todos.json`（需改成 App Group 容器）。

## 数据

`Application Support/PocketTodo/todos.json`，ISO8601 日期，纯文本，可直接备份或迁移。
