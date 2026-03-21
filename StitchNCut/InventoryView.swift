//
//  InventoryView.swift
//  StitchNCut
//

import SwiftUI

struct InventoryView: View {
    @ObservedObject var store: FlossStore
    @State private var showingBrowse = false
    @State private var expandedFlossID: DMCFloss.ID? = nil

    var body: some View {
        NavigationStack {
            Group {
                if store.inventoryFloss.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(store.inventoryFloss) { floss in
                            FlossRow(
                                floss: floss,
                                store: store,
                                isExpanded: expandedFlossID == floss.id,
                                onTap: {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        expandedFlossID = expandedFlossID == floss.id ? nil : floss.id
                                    }
                                }
                            )
                            .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                store.removeFromInventory(store.inventoryFloss[index].code)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("My Collection")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingBrowse = true
                    } label: {
                        Image(systemName: "magnifyingglass")
                    }
                }
                if !store.inventoryFloss.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        EditButton()
                    }
                }
            }
            .sheet(isPresented: $showingBrowse) {
                FlossListView(store: store, showDismissButton: true)
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView(
            "No Floss Yet",
            systemImage: "tray",
            description: Text("Browse floss and tap the + to add skeins to your collection.")
        )
    }
}
