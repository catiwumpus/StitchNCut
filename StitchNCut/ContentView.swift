//
//  ContentView.swift
//  StitchNCut
//

import SwiftUI

struct ContentView: View {
    @StateObject private var store = FlossStore()

    var body: some View {
        TabView {
            FlossListView(store: store)
                .tabItem {
                    Label("Browse", systemImage: "list.bullet")
                }

            InventoryView(store: store)
                .tabItem {
                    Label("My Floss", systemImage: "tray.full.fill")
                }

            ShoppingListView(store: store)
                .tabItem {
                    Label("Shopping List", systemImage: "cart.fill")
                }

            ProjectsView(store: store)
                .tabItem {
                    Label("Projects", systemImage: "folder.fill")
                }
        }
    }
}

#Preview {
    ContentView()
}
