//
//  ContentView.swift
//  dlamsd02
//
//  Created by Timo Vetter on 31.12.25.
//

import SwiftUI

struct ListView: View {
    @State private var todos: [TodoItem] = []
    @State private var createModeEnabled: Bool = false
    
    var body: some View {
        NavigationStack {
            List {
                if todos.isEmpty {
                    ContentUnavailableView(
                        "Keine Todos",
                        systemImage: "checklist"
                    )
                } else {
                    ForEach(todos) { todo in
                        Text(todo.title)
                    }
                }
            }
            .navigationTitle("Meine Todo Liste")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        createModeEnabled = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                if !todos.isEmpty {
                    ToolbarItem(placement: .automatic) {
                        EditButton()
                    }
                }
            }
        }
        .sheet(isPresented: $createModeEnabled) {
            AddItemView(onSave: save)
        }
    }
    
    func save(item: TodoItem) -> Void {
        withAnimation {
            todos.append(item)
        }
        createModeEnabled = false
    }
}

#Preview {
    ListView()
}
