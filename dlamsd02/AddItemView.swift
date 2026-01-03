//
//  AddItemView.swift
//  dlamsd02
//
//  Created by Timo Vetter on 03.01.26.
//

import SwiftUI

struct AddItemView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var description: String = ""

    var onSave: (TodoItem) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("Titel", text: $title)
                TextField("Beschreibung", text: $description)
            }
            .navigationTitle("Neues Todo")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        let item = TodoItem(title: title, description: description.isEmpty ? nil : description)
                        onSave(item)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
