import Foundation
import Combine
import SwiftUI

final class TodoStore: ObservableObject {
    @Published private(set) var items: [TodoItem] = []

    private let fileURL: URL
    private let seedKey = "PocketTodo.didSeed.v1"

    init() {
        let fm = FileManager.default
        let base = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fm.temporaryDirectory
        let dir = base.appendingPathComponent("PocketTodo", isDirectory: true)
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("todos.json")
        load()
        seedIfNeeded()
    }

    // MARK: - 读取

    var openItems: [TodoItem] {
        items.filter { !$0.isDone }
    }

    var completed: [TodoItem] {
        items.filter { $0.isDone }
            .sorted { ($0.completedAt ?? $0.createdAt) > ($1.completedAt ?? $1.createdAt) }
    }

    var completionRate: Double {
        guard !items.isEmpty else { return 0 }
        return Double(completed.count) / Double(items.count)
    }

    var dueTodayCount: Int {
        let calendar = Calendar.current
        return openItems.filter { item in
            guard let due = item.dueDate else { return false }
            return calendar.isDateInToday(due) || due < Date()
        }.count
    }

    func groups(filter: String) -> [TodoGroup] {
        let key = filter.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let base = openItems.filter { item in
            guard !key.isEmpty else { return true }
            return item.title.lowercased().contains(key) || item.note.lowercased().contains(key)
        }
        return TodoBucket.allCases.compactMap { bucket in
            let bucketItems = base.filter { $0.bucket() == bucket }
            guard !bucketItems.isEmpty else { return nil }
            return TodoGroup(bucket: bucket, items: bucketItems.sorted(by: Self.sortRule))
        }
    }

    private static func sortRule(_ a: TodoItem, _ b: TodoItem) -> Bool {
        switch (a.dueDate, b.dueDate) {
        case let (x?, y?):
            if x != y { return x < y }
            return a.priority.rawValue > b.priority.rawValue
        case (nil, .some):
            return false
        case (.some, nil):
            return true
        default:
            return a.createdAt < b.createdAt
        }
    }

    // MARK: - 写入

    func add(_ item: TodoItem) {
        items.append(item)
        persist()
    }

    func update(_ item: TodoItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index] = item
        } else {
            items.append(item)
        }
        persist()
    }

    func toggle(_ item: TodoItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].isDone.toggle()
        items[index].completedAt = items[index].isDone ? Date() : nil
        if items[index].isDone {
            ReminderScheduler.cancel(id: items[index].id)
        }
        persist()
    }

    func delete(_ item: TodoItem) {
        items.removeAll { $0.id == item.id }
        ReminderScheduler.cancel(id: item.id)
        persist()
    }

    func clearCompleted() {
        let done = items.filter { $0.isDone }
        for item in done { ReminderScheduler.cancel(id: item.id) }
        items.removeAll { $0.isDone }
        persist()
    }

    // MARK: - 导出

    func exportData() -> URL? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(items) else { return nil }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("pockettodo-export.json")
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    // MARK: - 落盘

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        items = (try? decoder.decode([TodoItem].self, from: data)) ?? []
    }

    private func persist() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(items) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    private func seedIfNeeded() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: seedKey), items.isEmpty else { return }
        let now = Date()
        items = [
            TodoItem(title: "把 PocketTodo 装到自己手机上",
                     note: "GitHub Actions 出包 → AltStore 签名安装",
                     dueDate: now.addingTimeInterval(3600),
                     priority: .high),
            TodoItem(title: "改一个自己真用得上的功能",
                     note: "点一下条目就能编辑；数据在 Application Support/todos.json",
                     dueDate: now.addingTimeInterval(86_400),
                     priority: .normal),
            TodoItem(title: "试试长按滑动删除、搜索、导出",
                     priority: .low)
        ]
        persist()
        defaults.set(true, forKey: seedKey)
    }
}
