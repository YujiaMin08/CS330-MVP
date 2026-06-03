//
//  ContentView.swift
//  CS330
//
//  Created by 闵雨佳 on 5/20/26.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var store: AppStore

    var body: some View {
        ScreenShell(store: store, hideTabBar: store.selectedTab == .scan || store.showGenerating) {
            Group {
                switch store.selectedTab {
                case .home:
                    HomeView(store: store)
                case .scan:
                    ScanView(store: store)
                case .recipes:
                    RecipesView(store: store)
                case .profile:
                    ProfileView(store: store)
                }
            }
        }
        .sheet(isPresented: $store.showAddItems) {
            AddItemsView(store: store)
        }
        #if os(iOS)
        .fullScreenCover(isPresented: $store.showGenerating) {
            GeneratingView(store: store)
        }
        #else
        .sheet(isPresented: $store.showGenerating) {
            GeneratingView(store: store)
        }
        #endif
    }
}
