//
//  FlossListView.swift
//  StitchNCut
//

import SwiftUI

struct FlossListView: View {
    @ObservedObject var store: FlossStore
    var showDismissButton: Bool = false
    @Environment(\.dismiss) private var dismiss

    @State private var searchText = ""
    @State private var selectedType: FlossType? = nil
    @State private var expandedFlossID: DMCFloss.ID? = nil

    var filtered: [DMCFloss] {
        store.allFloss.filter { floss in
            let matchesType = selectedType == nil || floss.type == selectedType
            let matchesSearch = searchText.isEmpty ||
                floss.code.localizedCaseInsensitiveContains(searchText) ||
                floss.name.localizedCaseInsensitiveContains(searchText)
            return matchesType && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                typeFilterBar
                List(filtered) { floss in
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
                .listStyle(.plain)
            }
            .navigationTitle("All Floss")
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search by number or name")
            .toolbar {
                if showDismissButton {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") { dismiss() }
                    }
                }
            }
        }
    }

    private var typeFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(label: "All", isSelected: selectedType == nil) {
                    selectedType = nil
                }
                ForEach(FlossType.allCases) { type in
                    FilterChip(label: type.rawValue, isSelected: selectedType == type) {
                        selectedType = selectedType == type ? nil : type
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(.bar)
    }
}

struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.accentColor : Color(.systemGray5),
                            in: Capsule())
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}

struct FlossRow: View {
    let floss: DMCFloss
    @ObservedObject var store: FlossStore
    let isExpanded: Bool
    let onTap: () -> Void

    var quantity: Int { store.quantity(for: floss.code) }
    var shopQty: Int { store.shoppingQuantity(for: floss.code) }
    var isOnList: Bool { store.isOnShoppingList(floss.code) }

    var body: some View {
        VStack(spacing: 0) {
            // Main row — tap to expand/collapse
            Button(action: onTap) {
                HStack(spacing: 12) {
                    Circle()
                        .fill(floss.color)
                        .frame(width: 40, height: 40)
                        .overlay(Circle().stroke(Color(.systemGray4), lineWidth: 0.5))

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(floss.code)
                                .font(.subheadline.bold())
                            if floss.type != .standard {
                                Text(floss.type.rawValue)
                                    .font(.caption2)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(Color(.systemGray5), in: Capsule())
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Text(floss.name)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }

                    Spacer()

                    HStack(spacing: 8) {
                        if quantity > 0 {
                            Label("\(quantity)", systemImage: "checkmark.circle.fill")
                                .font(.caption.bold())
                                .foregroundStyle(.green)
                                .labelStyle(.titleAndIcon)
                        }
                        if isOnList {
                            Image(systemName: "cart.fill")
                                .font(.caption)
                                .foregroundStyle(Color.accentColor)
                        }
                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                            .rotationEffect(.degrees(isExpanded ? 90 : 0))
                    }
                }
                .padding(.vertical, 8)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            // Expanded action controls
            if isExpanded {
                VStack(spacing: 0) {
                    Divider()
                    HStack(spacing: 0) {
                        // Collection quantity stepper
                        VStack(spacing: 4) {
                            Text("Collection")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            HStack(spacing: 0) {
                                Button {
                                    store.decrement(floss.code)
                                } label: {
                                    Image(systemName: "minus.circle")
                                        .font(.title3)
                                        .foregroundStyle(quantity > 0 ? .primary : .tertiary)
                                }
                                .disabled(quantity == 0)
                                .buttonStyle(.plain)

                                Text("\(quantity)")
                                    .font(.subheadline.monospacedDigit())
                                    .frame(minWidth: 28)
                                    .multilineTextAlignment(.center)

                                Button {
                                    store.increment(floss.code)
                                } label: {
                                    Image(systemName: "plus.circle")
                                        .font(.title3)
                                        .foregroundStyle(Color.accentColor)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)

                        Divider().frame(height: 36)

                        // Shopping list quantity stepper
                        VStack(spacing: 4) {
                            Text("Shopping List")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            HStack(spacing: 0) {
                                Button {
                                    store.setShoppingQuantity(floss.code, qty: shopQty - 1)
                                } label: {
                                    Image(systemName: "minus.circle")
                                        .font(.title3)
                                        .foregroundStyle(shopQty > 0 ? .primary : .tertiary)
                                }
                                .disabled(shopQty == 0)
                                .buttonStyle(.plain)

                                Text("\(shopQty)")
                                    .font(.subheadline.monospacedDigit())
                                    .frame(minWidth: 28)
                                    .multilineTextAlignment(.center)

                                Button {
                                    store.setShoppingQuantity(floss.code, qty: shopQty + 1)
                                } label: {
                                    Image(systemName: "plus.circle")
                                        .font(.title3)
                                        .foregroundStyle(Color.accentColor)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)

                        Divider().frame(height: 36)

                        // Details navigation
                        NavigationLink(destination: FlossDetailView(floss: floss, store: store)) {
                            VStack(spacing: 4) {
                                Text("Details")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                Image(systemName: "info.circle")
                                    .font(.title3)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)
                    }
                    .background(Color(.systemGray6))
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}
