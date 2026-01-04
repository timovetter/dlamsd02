//
//  TodoStore.swift
//  dlamsd02
//
//  Created by Timo Vetter on 03.01.26.
//

import Foundation
import SwiftData
import Combine

@MainActor
final class TodoStore: ObservableObject {
    @Published private(set) var todos: [TodoItem] = []

    let container: ModelContainer
    let context: ModelContext

    init(inMemory: Bool = false) {
        do {
            let config = ModelConfiguration(isStoredInMemoryOnly: inMemory)
            self.container = try ModelContainer(for: TodoItem.self, configurations: config)
            self.context = ModelContext(container)
            self.todos = (try? fetchTodos()) ?? []
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    func fetchTodos() throws -> [TodoItem] {
        try context.fetch(FetchDescriptor<TodoItem>())
    }

    func add(title: String, details: String?) throws -> TodoItem {
        let item = TodoItem(title: title, details: details)
        context.insert(item)
        try context.save()
        self.todos = try fetchTodos()
        return item
    }

    func delete(_ item: TodoItem) throws {
        context.delete(item)
        try context.save()
        self.todos = try fetchTodos()
    }

    func toggleCompleted(_ item: TodoItem) throws {
        item.done.toggle()
        try context.save()
        self.todos = try fetchTodos()
    }

    func save(_ item: TodoItem) throws {
        if item.modelContext == nil {
            context.insert(item)
        }
        try context.save()
        self.todos = try fetchTodos()
    }
}

