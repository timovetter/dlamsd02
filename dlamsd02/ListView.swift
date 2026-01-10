//
//  ContentView.swift
//  dlamsd02
//
//  Created by Timo Vetter on 31.12.25.
//

import SwiftUI

struct ListView: View {
    @State private var createModeEnabled: Bool = false
    @State private var selectedItem: TodoItem? = nil
    @State private var errorMessage: String? = nil
    @EnvironmentObject var store: TodoStore
    
    var body: some View {
        NavigationStack {
            List {
                if store.todos.isEmpty {
                    ContentUnavailableView(
                        "Keine Todos",
                        systemImage: "checklist"
                    )
                } else {
                    // Offene Todos
                    let openTodos = store.todos.filter { !$0.done }
                    let doneTodos = store.todos.filter { $0.done }

                    TodoSection(
                        title: "Offen",
                        items: openTodos,
                        onToggle: { item in
                            do { try store.toggleCompleted(item) } catch {
                                errorMessage = "Fehler beim Aktualisieren: \(error.localizedDescription)"
                                print("Failed to toggle todo: \(error)")
                            }
                        },
                        onSelect: { item in
                            selectedItem = item
                        },
                        onDelete: delete
                    )

                    // Abgeschlossene Todos
                    TodoSection(
                        title: "Abgeschlossen",
                        items: doneTodos,
                        onToggle: { item in
                            do { try store.toggleCompleted(item) } catch {
                                errorMessage = "Fehler beim Aktualisieren: \(error.localizedDescription)"
                                print("Failed to toggle todo: \(error)")
                            }
                        },
                        onSelect: { item in
                            selectedItem = item
                        },
                        onDelete: delete
                    )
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
            }
        }
        .sheet(isPresented: $createModeEnabled) {
            ItemDetailView(onSave: save)
        }
        .sheet(item: $selectedItem) { item in
            ItemDetailView(item: item, onSave: save)
        }
        .alert("Fehler", isPresented: .constant(errorMessage != nil), actions: {
            Button("OK") { errorMessage = nil }
        }, message: {
            if let errorMessage {
                Text(errorMessage)
            }
        })
    }
    
    func save(item: TodoItem) -> Void {
        withAnimation {
            do {
                try store.save(item)
            } catch {
                errorMessage = "Fehler beim Speichern des Eintrags: \(error.localizedDescription)"
                print("Failed to save todo: \(error)")
            }
        }
        createModeEnabled = false
        selectedItem = nil
    }
    
    func delete(at offsets: IndexSet) {
        withAnimation {
            let items = offsets.map { store.todos[$0] }
            for item in items {
                do {
                    try store.delete(item)
                } catch {
                    print("Failed to delete todo: \(error)")
                }
            }
        }
    }
}

#Preview {
    ListView()
        .environmentObject(TodoStore(inMemory: true))
}

