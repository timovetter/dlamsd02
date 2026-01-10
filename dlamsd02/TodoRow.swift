import SwiftUI

struct TodoRow: View {
    let todo: TodoItem
    var onToggle: (TodoItem) -> Void
    var onSelect: (TodoItem) -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button {
                onToggle(todo)
            } label: {
                Image(systemName: todo.done ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(todo.done ? .green : .secondary)
                    .accessibilityLabel(todo.done ? "Erledigt" : "Unerledigt")
            }
            .buttonStyle(.plain)

            Button {
                onSelect(todo)
            } label: {
                Text(todo.title)
                    .strikethrough(todo.done, pattern: .solid, color: .secondary)
                    .foregroundStyle(todo.done ? .secondary : .primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}
