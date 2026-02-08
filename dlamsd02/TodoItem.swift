//
//  TodoItem.swift
//  dlamsd02
//
//  Created by Timo Vetter on 03.01.26.
//

import Foundation
import SwiftData

@Model
final class TodoItem: Identifiable {
    @Attribute(.unique) var id: UUID = UUID()
    var title: String
    var details: String?
    var done: Bool = false
    var reminderDate: Date?

    init(title: String, details: String? = nil, done: Bool = false, reminderDate: Date? = nil) {
        self.title = title
        self.details = details
        self.done = done
        self.reminderDate = reminderDate
    }
}

