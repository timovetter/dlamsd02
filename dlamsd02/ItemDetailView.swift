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

    var item: TodoItem?
    var onSave: (TodoItem) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("Titel", text: $title)
                TextEditor(text: $description).frame(minHeight: 120)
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
                            onSave(item)
                        } else {
                            let newItem = TodoItem(title: title, details: description.isEmpty ? nil : description)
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
                }
            }
        }
    }
}
