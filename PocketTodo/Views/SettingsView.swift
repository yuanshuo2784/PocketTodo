import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: TodoStore
    @Environment(\.dismiss) private var dismiss
    @State private var exportURL: URL?
    @State private var showConfirmClear = false

    var body: some View {
        NavigationStack {
            List {
                Section("数据") {
                    HStack {
                        Text("总条目")
                        Spacer()
                        Text("\(store.items.count)").foregroundStyle(.secondary)
                    }
                    Button("清除已完成") {
                        showConfirmClear = true
                    }
                    if let url = exportURL {
                        ShareLink(item: url) {
                            Label("分享导出的 JSON", systemImage: "square.and.arrow.up")
                        }
                    } else {
                        Button("生成导出文件") {
                            exportURL = store.exportData()
                        }
                    }
                }

                Section("关于") {
                    LabeledContent("版本", value: "0.1.0")
                    LabeledContent("存储位置", value: "Application Support/todos.json")
                    Text("纯本地存储，不联网、不收集任何数据。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
            .confirmationDialog("清除所有已完成的待办？", isPresented: $showConfirmClear) {
                Button("清除", role: .destructive) { store.clearCompleted() }
            }
        }
    }
}
