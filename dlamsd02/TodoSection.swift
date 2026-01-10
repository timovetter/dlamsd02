import SwiftUI

struct TodoSection: View {
    let title: String
    let items: [TodoItem]
    var onToggle: (TodoItem) -> Void
    var onSelect: (TodoItem) -> Void
    var onDelete: (IndexSet) -> Void

    var body: some View {
        if !items.isEmpty {
            Section(title) {
                ForEach(items) { todo in
                    TodoRow(todo: todo, onToggle: onToggle, onSelect: onSelect)
                }
                .onDelete(perform: onDelete)
            }
        }
    }
}
