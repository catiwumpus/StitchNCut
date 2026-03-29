//
//  InventoryView.swift
//  StitchNCut
//

import SwiftUI

enum FlossFilter: Equatable {
    case all
    case owned
    case notOwned
    case type(FlossType)

    static func == (lhs: FlossFilter, rhs: FlossFilter) -> Bool {
        switch (lhs, rhs) {
        case (.all, .all), (.owned, .owned), (.notOwned, .notOwned):    return true
        case (.type(let a), .type(let b)):                               return a == b
        default:                                                         return false
        }
    }

    var isActive: Bool { self != .all }

    var label: String {
        switch self {
        case .all:          return "All Floss"
        case .owned:        return "Owned"
        case .notOwned:     return "Not Owned"
        case .type(let t):  return t.rawValue
        }
    }
}

struct InventoryView: View {
    @ObservedObject var store: FlossStore
    @State private var searchText = ""
    @State private var filter: FlossFilter = .all
    @State private var expandedFlossID: DMCFloss.ID? = nil

    var filtered: [DMCFloss] {
        store.allFloss.filter { floss in
            let matchesFilter: Bool
            switch filter {
            case .all:
                matchesFilter = true
            case .owned:
                matchesFilter = store.quantity(for: floss.code) > 0
            case .notOwned:
                matchesFilter = store.quantity(for: floss.code) == 0
            case .type(let t):
                matchesFilter = floss.type == t
            }
            let matchesSearch = searchText.isEmpty ||
                floss.code.localizedCaseInsensitiveContains(searchText) ||
                floss.name.localizedCaseInsensitiveContains(searchText)
            return matchesFilter && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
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

                filterFAB
                    .padding(.trailing, 20)
                    .padding(.bottom, 28)
            }
            .navigationTitle("My Floss")
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search by number or name"
            )
        }
    }

    private var filterFAB: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                filter = filter == .owned ? .all : .owned
            }
        } label: {
            ZStack {
                Circle()
                    .fill(filter.isActive ? Color.accentColor : Color(.secondarySystemBackground))
                    .frame(width: 56, height: 56)
                    .shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 4)

                Image(systemName: filter.isActive
                      ? "line.3.horizontal.decrease.circle.fill"
                      : "line.3.horizontal.decrease.circle")
                    .font(.title2)
                    .foregroundStyle(filter.isActive ? .white : Color.accentColor)
            }
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                withAnimation { filter = .all }
            } label: {
                Label("All Floss", systemImage: "tray.full")
            }

            Button {
                withAnimation { filter = .owned }
            } label: {
                Label("Owned", systemImage: "checkmark.circle.fill")
            }

            Button {
                withAnimation { filter = .notOwned }
            } label: {
                Label("Not Owned", systemImage: "xmark.circle")
            }

            Divider()

            ForEach(FlossType.allCases) { type in
                Button {
                    withAnimation { filter = .type(type) }
                } label: {
                    Label(type.rawValue, systemImage: type.systemImage)
                }
            }
        }
    }
}
