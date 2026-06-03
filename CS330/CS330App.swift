//
//  CS330App.swift
//  CS330
//
//  Created by 闵雨佳 on 5/20/26.
//

import SwiftUI

@main
struct CS330App: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
        }
    }
}
