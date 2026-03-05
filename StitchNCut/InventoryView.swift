//
//  InventoryView.swift
//  StitchNCut
//

import SwiftUI

struct InventoryView: View {
    @ObservedObject var store: FlossStore

    var body: some View {
        NavigationStack {
            Group {
                if store.inventoryFloss.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(store.inventoryFloss) { floss in
                            NavigationLink(destination: FlossDetailView(floss: floss, store: store)) {
                                InventoryRow(floss: floss, store: store)
                            }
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
                if !store.inventoryFloss.isEmpty {
                    EditButton()
                }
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

struct InventoryRow: View {
    let floss: DMCFloss
    @ObservedObject var store: FlossStore

    var quantity: Int { store.quantity(for: floss.code) }

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 6)
                .fill(floss.color)
                .frame(width: 44, height: 44)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(.systemGray4), lineWidth: 0.5))

            VStack(alignment: .leading, spacing: 2) {
                Text("DMC \(floss.code)")
                    .font(.subheadline.bold())
                Text(floss.name)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            QuantityStepper(code: floss.code, store: store)
        }
        .padding(.vertical, 4)
    }
}
