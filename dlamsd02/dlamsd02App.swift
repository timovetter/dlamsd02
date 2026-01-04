//
//  dlamsd02App.swift
//  dlamsd02
//
//  Created by Timo Vetter on 31.12.25.
//

import SwiftUI

@main
struct dlamsd02App: App {
    var body: some Scene {
        WindowGroup {
            ListView().environmentObject(TodoStore())
        }
    }
}
