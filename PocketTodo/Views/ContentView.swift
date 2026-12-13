import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: TodoStore
    @State private var showingEditor = false
    @State private var editingItem: TodoItem?
    @State private var search = ""
    @State private var showingCompleted = false
    @State private var showingSettings = false

    var body: some View {
        NavigationStack {
            List {
                summarySection
                ForEach(store.groups(filter: search)) { group in
                    Section {
                        ForEach(group.items) { item in
                            row(for: item)
                        }
                    } header: {
                        HStack {
                            Text(group.bucket.rawValue)
                            Spacer()
                            Text("\(group.items.count)")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                completedSection
            }
            .listStyle(.insetGrouped)
            .navigationTitle("PocketTodo")
            .searchable(text: $search, prompt: "搜索标题或备注")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editingItem = nil
                        showingEditor = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingEditor) {
                TodoEditorView(item: nil) { saved in
                    store.update(saved)
                    ReminderScheduler.schedule(for: saved, minutesBefore: 5)
                }
            }
            .sheet(item: $editingItem) { item in
                TodoEditorView(item: item) { saved in
                    store.update(saved)
                    ReminderScheduler.schedule(for: saved, minutesBefore: 5)
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .overlay {
                if store.items.isEmpty {
                    ContentUnavailableView("还没待办", systemImage: "tray",
                                           description: Text("右上角 + 新建第一条。"))
                } else if store.openItems.isEmpty {
                    ContentUnavailableView("全清了", systemImage: "checkmark.seal",
                                           description: Text("今天没有待办，去喝杯水。"))
                }
            }
        }
    }

    private var summarySection: some View {
        Section {
            HStack(spacing: 16) {
                stat(title: "未完成", value: "\(store.openItems.count)", tint: .indigo)
                stat(title: "今天到期", value: "\(store.dueTodayCount)", tint: .orange)
                stat(title: "完成率",
                     value: String(format: "%.0f%%", store.completionRate * 100),
                     tint: .green)
            }
            .padding(.vertical, 4)
        }
    }

    private func stat(title: String, value: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.title2.bold()).foregroundStyle(tint)
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(for item: TodoItem) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Button {
                store.toggle(item)
            } label: {
                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.isDone ? .green : .secondary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .strikethrough(item.isDone)
                    .foregroundStyle(item.isDone ? .secondary : .primary)
                if !item.note.isEmpty {
                    Text(item.note).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                }
                if let due = item.dueDate {
                    Label(due.formatted(date: .abbreviated, time: .shortened),
                          systemImage: "clock")
                        .font(.caption2)
                        .foregroundStyle(item.isOverdue ? .red : .secondary)
                }
            }
            Spacer()
            Circle()
                .fill(color(for: item.priority))
                .frame(width: 8, height: 8)
                .padding(.top, 7)
        }
        .contentShape(Rectangle())
        .onTapGesture { editingItem = item }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                store.delete(item)
            } label: {
                Label("删除", systemImage: "trash")
            }
            Button {
                editingItem = item
            } label: {
                Label("编辑", systemImage: "pencil")
            }
            .tint(.indigo)
        }
    }

    @ViewBuilder
    private var completedSection: some View {
        if !store.completed.isEmpty {
            Section {
                if showingCompleted {
                    ForEach(store.completed) { item in
                        row(for: item)
                    }
                }
            } header: {
                HStack {
                    Text("已完成 \(store.completed.count)")
                    Spacer()
                    Button(showingCompleted ? "收起" : "展开") {
                        withAnimation { showingCompleted.toggle() }
                    }
                    .font(.caption)
                }
            }
        }
    }

    private func color(for priority: TodoPriority) -> Color {
        switch priority {
        case .low: return .gray.opacity(0.4)
        case .normal: return .blue.opacity(0.6)
        case .high: return .red
        }
    }
}
