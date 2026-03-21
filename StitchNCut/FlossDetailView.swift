//
//  FlossDetailView.swift
//  StitchNCut
//

import SwiftUI

struct FlossDetailView: View {
    let floss: DMCFloss
    @ObservedObject var store: FlossStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Large color swatch
                Rectangle()
                    .fill(floss.color)
                    .frame(maxWidth: .infinity)
                    .frame(height: 220)
                    .overlay(alignment: .bottom) {
                        LinearGradient(
                            colors: [.clear, .black.opacity(0.3)],
                            startPoint: .center,
                            endPoint: .bottom
                        )
                    }
                    .overlay(alignment: .bottomLeading) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("DMC \(floss.code)")
                                .font(.title2.bold())
                                .foregroundStyle(.white)
                            Text(floss.name)
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.9))
                        }
                        .padding(16)
                    }

                VStack(spacing: 20) {
                    // Type badge
                    HStack {
                        Label(floss.type.rawValue, systemImage: floss.type.systemImage)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(floss.hex.uppercased())
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 20)

                    Divider()

                    // Inventory section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("My Collection")
                            .font(.headline)
                        HStack {
                            Text("Skeins owned")
                                .foregroundStyle(.secondary)
                            Spacer()
                            QuantityStepper(code: floss.code, store: store)
                        }
                    }

                    Divider()

                    // Shopping list section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Shopping List")
                            .font(.headline)
                        HStack {
                            Text("Skeins needed")
                                .foregroundStyle(.secondary)
                            Spacer()
                            ShoppingQuantityStepper(code: floss.code, store: store)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .ignoresSafeArea(edges: .top)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ShoppingQuantityStepper: View {
    let code: String
    @ObservedObject var store: FlossStore

    var qty: Int { store.shoppingQuantity(for: code) }

    var body: some View {
        HStack(spacing: 0) {
            Button {
                store.setShoppingQuantity(code, qty: qty - 1)
            } label: {
                Image(systemName: "minus")
                    .frame(width: 36, height: 36)
            }
            .disabled(qty <= 0)

            Text("\(qty)")
                .font(.title3.monospacedDigit())
                .frame(minWidth: 40)
                .multilineTextAlignment(.center)

            Button {
                store.setShoppingQuantity(code, qty: qty + 1)
            } label: {
                Image(systemName: "plus")
                    .frame(width: 36, height: 36)
            }
        }
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
    }
}

struct QuantityStepper: View {
    let code: String
    @ObservedObject var store: FlossStore

    var quantity: Int { store.quantity(for: code) }

    var body: some View {
        HStack(spacing: 0) {
            Button {
                store.decrement(code)
            } label: {
                Image(systemName: "minus")
                    .frame(width: 36, height: 36)
            }
            .disabled(quantity == 0)

            Text("\(quantity)")
                .font(.title3.monospacedDigit())
                .frame(minWidth: 40)
                .multilineTextAlignment(.center)

            Button {
                store.increment(code)
            } label: {
                Image(systemName: "plus")
                    .frame(width: 36, height: 36)
            }
        }
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
    }
}
