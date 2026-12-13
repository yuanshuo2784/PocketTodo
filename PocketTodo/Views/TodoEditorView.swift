import SwiftUI

struct TodoEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: TodoItem
    @State private var hasDueDate: Bool
    private let isNew: Bool
    private let onSave: (TodoItem) -> Void

    init(item: TodoItem?, onSave: @escaping (TodoItem) -> Void) {
        let base = item ?? TodoItem(title: "")
        _draft = State(initialValue: base)
        _hasDueDate = State(initialValue: base.dueDate != nil)
        isNew = item == nil
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("要做什么", text: $draft.title, axis: .vertical)
                        .lineLimit(1...3)
                    TextField("备注（可选）", text: $draft.note, axis: .vertical)
                        .lineLimit(1...4)
                }

                Section {
                    Toggle("设定时间", isOn: $hasDueDate.animation())
                    if hasDueDate {
                        DatePicker("到期", selection: Binding(
                            get: { draft.dueDate ?? Date().addingTimeInterval(3600) },
                            set: { draft.dueDate = $0 }
                        ), displayedComponents: [.date, .hourAndMinute])
                    }
                }

                Section {
                    Picker("优先级", selection: $draft.priority) {
                        ForEach(TodoPriority.allCases) { level in
                            Text(level.label).tag(level)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle(isNew ? "新待办" : "编辑")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        var result = draft
                        result.title = result.title.trimmingCharacters(in: .whitespacesAndNewlines)
                        if result.title.isEmpty { result.title = "未命名" }
                        result.dueDate = hasDueDate ? (draft.dueDate ?? Date().addingTimeInterval(3600)) : nil
                        onSave(result)
                        dismiss()
                    }
                    .disabled(draft.title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
