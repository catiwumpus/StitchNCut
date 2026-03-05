//
//  FlossListView.swift
//  StitchNCut
//

import SwiftUI

struct FlossListView: View {
    @ObservedObject var store: FlossStore
    @State private var searchText = ""
    @State private var selectedType: FlossType? = nil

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
                    NavigationLink(destination: FlossDetailView(floss: floss, store: store)) {
                        FlossRow(floss: floss, store: store)
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("All Floss")
            .searchable(text: $searchText, prompt: "Search by number or name")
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
            .padding(.vertical, 10)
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

    var quantity: Int { store.quantity(for: floss.code) }
    var isOnList: Bool { store.isOnShoppingList(floss.code) }

    var body: some View {
        HStack(spacing: 12) {
            // Color swatch
            Circle()
                .fill(floss.color)
                .frame(width: 40, height: 40)
                .overlay(Circle().stroke(Color(.systemGray4), lineWidth: 0.5))

            // Info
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

            // Status indicators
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
            }
        }
        .padding(.vertical, 4)
    }
}
