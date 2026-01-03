//
//  TodoItem.swift
//  dlamsd02
//
//  Created by Timo Vetter on 03.01.26.
//

import Foundation

struct TodoItem: Identifiable {
    let id: UUID = UUID()
    var title: String
    var description: String?
    var done: Bool = false

    init(title: String, description: String? = nil, done: Bool = false) {
        self.title = title
        self.description = description
        self.done = done
    }
}
