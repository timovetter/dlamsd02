//
//  TodoStore.swift
//  dlamsd02
//
//  Created by Timo Vetter on 03.01.26.
//

import Foundation
import SwiftData
import Combine
import UserNotifications

@MainActor
final class TodoStore: ObservableObject {
    @Published private(set) var todos: [TodoItem] = []

    let container: ModelContainer
    let context: ModelContext
    private let notificationCenter = UNUserNotificationCenter.current()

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

    private func requestNotificationAuthorizationIfNeeded() async {
        let settings = await notificationCenter.notificationSettings()
        if settings.authorizationStatus == .notDetermined {
            do {
                let granted = try await notificationCenter.requestAuthorization(options: [.alert, .sound, .badge])
                if !granted {
                    print("Notification authorization not granted")
                }
            } catch {
                print("Failed to request notification authorization: \(error)")
            }
        }
    }

    private func scheduleReminder(for item: TodoItem) async {
        guard let date = item.reminderDate else { return }
        let content = UNMutableNotificationContent()
        content.title = "Erinnerung"
        content.body = item.title
        content.sound = .default

        var dateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        dateComponents.second = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        let request = UNNotificationRequest(identifier: item.id.uuidString, content: content, trigger: trigger)
        do {
            try await notificationCenter.add(request)
        } catch {
            print("Failed to schedule notification: \(error)")
        }
    }

    private func cancelReminder(for item: TodoItem) async {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [item.id.uuidString])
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
        Task { [weak self] in
            await self?.cancelReminder(for: item)
        }
    }

    func toggleCompleted(_ item: TodoItem) throws {
        item.done.toggle()
        if item.done {
            item.reminderDate = nil
        }
        try context.save()
        self.todos = try fetchTodos()
        Task { [weak self] in
            guard let self else { return }
            if item.done {
                await self.cancelReminder(for: item)
            }
        }
    }

    func save(_ item: TodoItem) throws {
        if item.modelContext == nil {
            context.insert(item)
        }
        try context.save()
        self.todos = try fetchTodos()
        Task { [weak self] in
            guard let self else { return }
            await self.requestNotificationAuthorizationIfNeeded()
            if item.reminderDate != nil {
                await self.cancelReminder(for: item)
                await self.scheduleReminder(for: item)
            } else {
                await self.cancelReminder(for: item)
            }
        }
    }
}

