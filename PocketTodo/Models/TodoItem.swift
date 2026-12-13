import Foundation

enum TodoPriority: Int, Codable, CaseIterable, Identifiable {
    case low = 0
    case normal = 1
    case high = 2

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .low: return "低"
        case .normal: return "普通"
        case .high: return "重要"
        }
    }
}

struct TodoItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var note: String = ""
    var dueDate: Date? = nil
    var priority: TodoPriority = .normal
    var isDone: Bool = false
    var createdAt: Date = Date()
    var completedAt: Date? = nil

    var isOverdue: Bool {
        guard let dueDate = dueDate, !isDone else { return false }
        return dueDate < Date()
    }
}

enum TodoBucket: String, CaseIterable, Identifiable {
    case overdue = "已逾期"
    case today = "今天"
    case week = "本周"
    case later = "以后"
    case someday = "没定日子"

    var id: String { rawValue }
}

struct TodoGroup: Identifiable {
    let bucket: TodoBucket
    let items: [TodoItem]
    var id: String { bucket.id }
}

extension TodoItem {
    func bucket(now: Date = Date(), calendar: Calendar = .current) -> TodoBucket {
        guard let due = dueDate else { return .someday }
        if due < now { return .overdue }
        if calendar.isDateInToday(due) { return .today }
        let weekEnd = calendar.date(byAdding: .day, value: 7, to: calendar.startOfDay(for: now)) ?? now
        return due < weekEnd ? .week : .later
    }
}
