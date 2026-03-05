//
//  ShoppingListView.swift
//  StitchNCut
//

import SwiftUI

struct ShoppingListView: View {
    @ObservedObject var store: FlossStore
    @State private var showingPurchaseConfirmation = false
    @State private var showingShareSheet = false
    @State private var shareText = ""

    var body: some View {
        NavigationStack {
            Group {
                if store.shoppingFloss.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(store.shoppingFloss) { floss in
                            NavigationLink(destination: FlossDetailView(floss: floss, store: store)) {
                                ShoppingRow(floss: floss, store: store)
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                store.toggleShoppingList(store.shoppingFloss[index].code)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Shopping List")
            .toolbar {
                if !store.shoppingFloss.isEmpty {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Button {
                            shareText = store.shareShoppingList()
                            showingShareSheet = true
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                        }

                        Button("Mark All Purchased") {
                            showingPurchaseConfirmation = true
                        }
                        .tint(.green)
                    }
                }
            }
            .confirmationDialog(
                "Mark all items as purchased?",
                isPresented: $showingPurchaseConfirmation,
                titleVisibility: .visible
            ) {
                Button("Mark as Purchased") {
                    store.markAllPurchased()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will add one skein of each item to your collection and clear the list.")
            }
            .sheet(isPresented: $showingShareSheet) {
                ShareSheet(text: shareText)
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView(
            "Shopping List Empty",
            systemImage: "cart",
            description: Text("Browse floss and tap the cart icon to add colors you need.")
        )
    }
}

struct ShoppingRow: View {
    let floss: DMCFloss
    @ObservedObject var store: FlossStore

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(floss.color)
                .frame(width: 40, height: 40)
                .overlay(Circle().stroke(Color(.systemGray4), lineWidth: 0.5))

            VStack(alignment: .leading, spacing: 2) {
                Text("DMC \(floss.code)")
                    .font(.subheadline.bold())
                Text(floss.name)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                store.toggleShoppingList(floss.code)
            } label: {
                Image(systemName: "cart.fill.badge.minus")
                    .foregroundStyle(.red)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let text: String

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [text], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
