//
//  AddItemView.swift
//  dlamsd02
//
//  Created by Timo Vetter on 03.01.26.
//

import SwiftUI

struct ItemDetailView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var description: String = ""
    @State private var reminderEnabled: Bool = false
    @State private var reminderDate: Date = Date()

    var item: TodoItem?
    var onSave: (TodoItem) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("Titel", text: $title)
                TextEditor(text: $description).frame(minHeight: 120)
                Section("Erinnerung") {
                    Toggle("Erinnerung aktivieren", isOn: $reminderEnabled)
                    if reminderEnabled {
                        DatePicker("Datum & Uhrzeit", selection: $reminderDate, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                    }
                }
            }
            .navigationTitle(item == nil ? "Neues Todo" : "Todo bearbeiten")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        if let item {
                            item.title = title
                            item.details = description.isEmpty ? nil : description
                            item.reminderDate = reminderEnabled ? reminderDate : nil
                            onSave(item)
                        } else {
                            let newItem = TodoItem(title: title, details: description.isEmpty ? nil : description, reminderDate: reminderEnabled ? reminderDate : nil)
                            onSave(newItem)
                        }
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                if let item {
                    title = item.title
                    description = item.details ?? ""
                    if let date = item.reminderDate {
                        reminderEnabled = true
                        reminderDate = date
                    } else {
                        reminderEnabled = false
                        reminderDate = Date()
                    }
                } else {
                    reminderEnabled = false
                    reminderDate = Date()
                }
            }
        }
    }
}
