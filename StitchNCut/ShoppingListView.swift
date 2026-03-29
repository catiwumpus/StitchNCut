//
//  ShoppingListView.swift
//  StitchNCut
//

import SwiftUI

struct ShoppingListView: View {
    @ObservedObject var store: FlossStore
    @State private var purchaseSheetFloss: DMCFloss? = nil
    @State private var collectionSheetFloss: DMCFloss? = nil

    var isEmpty: Bool { store.shoppingFloss.isEmpty && store.purchasedFloss.isEmpty }

    var body: some View {
        NavigationStack {
            Group {
                if isEmpty {
                    emptyState
                } else {
                    List {
                        if !store.shoppingFloss.isEmpty {
                            needToBuySection
                        }
                        if !store.purchasedFloss.isEmpty {
                            purchasedSection
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Shopping List")
            .sheet(item: $purchaseSheetFloss) { floss in
                MarkPurchasedSheet(floss: floss, store: store)
                    .presentationDetents([.height(260)])
                    .presentationDragIndicator(.visible)
            }
            .sheet(item: $collectionSheetFloss) { floss in
                AddToCollectionSheet(floss: floss, store: store)
                    .presentationDetents([.height(240)])
                    .presentationDragIndicator(.visible)
            }
        }
    }

    // MARK: - Sections

    private var needToBuySection: some View {
        Section {
            ForEach(store.shoppingFloss) { floss in
                ShoppingRow(floss: floss, store: store, onMarkPurchased: {
                    purchaseSheetFloss = floss
                })
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        store.setShoppingQuantity(floss.code, qty: 0)
                    } label: {
                        Label("Remove", systemImage: "trash")
                    }
                }
            }
        } header: {
            HStack {
                Text("Need to Buy")
                Spacer()
                Button("Mark All Purchased") {
                    store.markAllPurchased()
                }
                .font(.caption)
                .tint(.green)
                .textCase(nil)
            }
        }
    }

    private var purchasedSection: some View {
        Section {
            ForEach(store.purchasedFloss) { floss in
                PurchasedRow(floss: floss, store: store, onMoveToCollection: {
                    collectionSheetFloss = floss
                })
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button {
                        collectionSheetFloss = floss
                    } label: {
                        Label("Add to Collection", systemImage: "plus.circle.fill")
                    }
                    .tint(.green)

                    Button(role: .destructive) {
                        store.removeFromPurchased(floss.code)
                    } label: {
                        Label("Remove", systemImage: "trash")
                    }
                }
            }
        } header: {
            HStack {
                Text("Purchased")
                Spacer()
                Button("Move All to Collection") {
                    store.moveAllToCollection()
                }
                .font(.caption)
                .tint(.accentColor)
                .textCase(nil)
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        ContentUnavailableView(
            "Shopping List Empty",
            systemImage: "cart",
            description: Text("Browse floss and use the Shopping List stepper to add colors you need.")
        )
    }
}

// MARK: - Shopping Row (Need to Buy)

struct ShoppingRow: View {
    let floss: DMCFloss
    @ObservedObject var store: FlossStore
    let onMarkPurchased: () -> Void

    var qty: Int { store.shoppingQuantity(for: floss.code) }

    var body: some View {
        NavigationLink(destination: FlossDetailView(floss: floss, store: store)) {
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

                // Inline quantity stepper
                HStack(spacing: 2) {
                    Button {
                        store.setShoppingQuantity(floss.code, qty: qty - 1)
                    } label: {
                        Image(systemName: "minus.circle")
                            .font(.title3)
                            .foregroundStyle(qty > 1 ? .primary : .tertiary)
                    }
                    .disabled(qty <= 1)
                    .buttonStyle(.plain)

                    Text("\(qty)")
                        .font(.subheadline.monospacedDigit())
                        .frame(minWidth: 26)
                        .multilineTextAlignment(.center)

                    Button {
                        store.setShoppingQuantity(floss.code, qty: qty + 1)
                    } label: {
                        Image(systemName: "plus.circle")
                            .font(.title3)
                            .foregroundStyle(Color.accentColor)
                    }
                    .buttonStyle(.plain)
                }

                // Mark purchased button
                Button(action: onMarkPurchased) {
                    Image(systemName: "checkmark.circle")
                        .font(.title3)
                        .foregroundStyle(.green)
                }
                .buttonStyle(.plain)
                .padding(.leading, 4)
            }
            .padding(.vertical, 4)
        }
    }
}

// MARK: - Mark Purchased Sheet

struct MarkPurchasedSheet: View {
    let floss: DMCFloss
    @ObservedObject var store: FlossStore
    @Environment(\.dismiss) private var dismiss

    @State private var qtyToMark: Int = 0

    var needed: Int { store.shoppingQuantity(for: floss.code) }

    var body: some View {
        VStack(spacing: 24) {
            // Floss header
            HStack(spacing: 12) {
                Circle()
                    .fill(floss.color)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color(.systemGray4), lineWidth: 0.5))
                VStack(alignment: .leading, spacing: 2) {
                    Text("DMC \(floss.code)")
                        .font(.headline)
                    Text(floss.name)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)

            Divider()

            // Quantity picker
            VStack(spacing: 8) {
                Text("Skeins to mark as purchased")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 0) {
                    Button {
                        if qtyToMark > 1 { qtyToMark -= 1 }
                    } label: {
                        Image(systemName: "minus")
                            .frame(width: 44, height: 44)
                    }
                    .disabled(qtyToMark <= 1)

                    Text("\(qtyToMark)")
                        .font(.title2.monospacedDigit())
                        .frame(minWidth: 56)
                        .multilineTextAlignment(.center)

                    Button {
                        if qtyToMark < needed { qtyToMark += 1 }
                    } label: {
                        Image(systemName: "plus")
                            .frame(width: 44, height: 44)
                    }
                    .disabled(qtyToMark >= needed)
                }
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))

                if qtyToMark < needed {
                    Text("\(needed - qtyToMark) skein\(needed - qtyToMark == 1 ? "" : "s") will remain in Need to Buy")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("All \(needed) skein\(needed == 1 ? "" : "s") will be marked purchased")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 24)

            // Confirm button
            Button {
                store.markPartialPurchased(floss.code, qty: qtyToMark)
                dismiss()
            } label: {
                Text("Mark \(qtyToMark) as Purchased")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(.green, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 8)
        }
        .onAppear { qtyToMark = needed }
    }
}

// MARK: - Add to Collection Sheet

struct AddToCollectionSheet: View {
    let floss: DMCFloss
    @ObservedObject var store: FlossStore
    @Environment(\.dismiss) private var dismiss

    var qty: Int { store.purchasedQuantity(for: floss.code) }

    var body: some View {
        VStack(spacing: 0) {
            // Floss header
            HStack(spacing: 12) {
                Circle()
                    .fill(floss.color)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color(.systemGray4), lineWidth: 0.5))
                VStack(alignment: .leading, spacing: 2) {
                    Text("DMC \(floss.code)")
                        .font(.headline)
                    Text(floss.name)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("\(qty) skein\(qty == 1 ? "" : "s")")
                    .font(.caption.bold())
                    .foregroundStyle(.green)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.green.opacity(0.15), in: Capsule())
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 16)

            Divider()

            VStack(spacing: 10) {
                Text("Add to your collection?")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 16)

                // Add to collection — increments inventory count
                Button {
                    store.moveToCollection(floss.code)
                    dismiss()
                } label: {
                    Label("Yes, Add to Collection", systemImage: "plus.circle.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 12))
                        .foregroundStyle(.white)
                }

                // Replace only — removes from purchased without changing inventory count
                Button {
                    store.removeFromPurchased(floss.code)
                    dismiss()
                } label: {
                    Text("No, Just Remove")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                        .foregroundStyle(.primary)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }
}

// MARK: - Purchased Row

struct PurchasedRow: View {
    let floss: DMCFloss
    @ObservedObject var store: FlossStore
    let onMoveToCollection: () -> Void

    var qty: Int { store.purchasedQuantity(for: floss.code) }

    var body: some View {
        NavigationLink(destination: FlossDetailView(floss: floss, store: store)) {
            HStack(spacing: 12) {
                Circle()
                    .fill(floss.color)
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(Color(.systemGray4), lineWidth: 0.5))
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.green)
                            .background(Color(.systemBackground), in: Circle())
                    }

                VStack(alignment: .leading, spacing: 2) {
                    Text("DMC \(floss.code)")
                        .font(.subheadline.bold())
                    Text(floss.name)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text("\(qty) skein\(qty == 1 ? "" : "s")")
                    .font(.caption.bold())
                    .foregroundStyle(.green)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.green.opacity(0.15), in: Capsule())

                Button(action: onMoveToCollection) {
                    Image(systemName: "tray.and.arrow.down.fill")
                        .font(.title3)
                        .foregroundStyle(Color.accentColor)
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 4)
        }
    }
}
