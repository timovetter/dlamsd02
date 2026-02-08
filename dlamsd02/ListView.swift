//
//  ContentView.swift
//  dlamsd02
//
//  Created by Timo Vetter on 31.12.25.
//

import SwiftUI

struct ListView: View {
    @State private var sheetState: SheetState?
    @State private var errorMessage: String?
    @State private var isShowingError = false
    @EnvironmentObject var store: TodoStore

    enum SheetState: Identifiable {
        case create
        case edit(TodoItem)

        var id: String {
            switch self {
            case .create: return "create"
            case .edit(let item): return item.id.uuidString
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            List {
                if store.todos.isEmpty {
                    ContentUnavailableView(
                        "Keine Todos",
                        systemImage: "checklist"
                    )
                } else {
                    let openTodos = store.todos.filter { !$0.done }
                    let doneTodos = store.todos.filter { $0.done }

                    let handleToggle: (TodoItem) -> Void = { item in
                        do { try store.toggleCompleted(item) } catch {
                            errorMessage = "Fehler beim Aktualisieren: \(error.localizedDescription)"
                            isShowingError = true
                        }
                    }

                    TodoSection(
                        title: "Offen",
                        items: openTodos,
                        onToggle: handleToggle,
                        onSelect: { item in
                            sheetState = .edit(item)
                        },
                        onDelete: { offsets in
                            delete(items: openTodos, at: offsets)
                        }
                    )

                    TodoSection(
                        title: "Abgeschlossen",
                        items: doneTodos,
                        onToggle: handleToggle,
                        onSelect: { item in
                            sheetState = .edit(item)
                        },
                        onDelete: { offsets in
                            delete(items: doneTodos, at: offsets)
                        }
                    )
                }
            }
            .navigationTitle("Meine Todo Liste")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        sheetState = .create
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
        .sheet(item: $sheetState) { state in
            switch state {
            case .create:
                ItemDetailView(onSave: save)
            case .edit(let item):
                ItemDetailView(item: item, onSave: save)
            }
        }
        .alert("Fehler", isPresented: $isShowingError, actions: {
            Button("OK") { errorMessage = nil }
        }, message: {
            if let errorMessage {
                Text(errorMessage)
            }
        })
    }
    
    func save(item: TodoItem) {
        withAnimation {
            do {
                try store.save(item)
            } catch {
                errorMessage = "Fehler beim Speichern des Eintrags: \(error.localizedDescription)"
                isShowingError = true
            }
        }
        sheetState = nil
    }
    
    func delete(items: [TodoItem], at offsets: IndexSet) {
        withAnimation {
            let toDelete = offsets.map { items[$0] }
            for item in toDelete {
                do {
                    try store.delete(item)
                } catch {
                    errorMessage = "Fehler beim Löschen des Eintrags: \(error.localizedDescription)"
                    isShowingError = true
                }
            }
        }
    }
    
    func delete(at offsets: IndexSet) {
        delete(items: store.todos, at: offsets)
    }
}

#Preview {
    ListView()
        .environmentObject(TodoStore(inMemory: true))
}

