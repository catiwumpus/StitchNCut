//
//  ProjectDetailView.swift
//  StitchNCut
//

import SwiftUI

struct ProjectDetailView: View {
    let project: Project
    @ObservedObject var store: FlossStore
    @State private var showingAddFloss = false
    @State private var isRenamingProject = false
    @State private var newName = ""

    private var currentProject: Project {
        store.projects.first(where: { $0.id == project.id }) ?? project
    }

    private var projectFloss: [DMCFloss] {
        store.floss(in: currentProject)
    }

    var body: some View {
        Group {
            if projectFloss.isEmpty {
                emptyState
            } else {
                List {
                    ForEach(projectFloss) { floss in
                        NavigationLink(destination: FlossDetailView(floss: floss, store: store)) {
                            ProjectFlossRow(floss: floss, store: store)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                store.removeFloss(floss.code, from: project.id)
                            } label: {
                                Label("Remove", systemImage: "minus.circle")
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle(currentProject.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    newName = currentProject.name
                    isRenamingProject = true
                } label: {
                    Image(systemName: "pencil")
                }

                Button {
                    showingAddFloss = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddFloss) {
            AddFlossToProjectSheet(projectID: project.id, store: store)
        }
        .alert("Rename Project", isPresented: $isRenamingProject) {
            TextField("Project name", text: $newName)
            Button("Save") {
                let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    store.renameProject(project.id, to: trimmed)
                }
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var emptyState: some View {
        ContentUnavailableView(
            "No Floss Added",
            systemImage: "plus.circle",
            description: Text("Tap + to add floss colors to this project.")
        )
    }
}

// MARK: - Project Floss Row

struct ProjectFlossRow: View {
    let floss: DMCFloss
    @ObservedObject var store: FlossStore

    private var quantity: Int { store.quantity(for: floss.code) }
    private var onHand: Bool { quantity > 0 }

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(floss.color)
                .frame(width: 40, height: 40)
                .overlay(Circle().stroke(Color(.systemGray4), lineWidth: 0.5))

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text("DMC \(floss.code)")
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

            if onHand {
                Label("\(quantity)", systemImage: "checkmark.circle.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.green)
                    .labelStyle(.titleAndIcon)
            } else {
                Label("Needed", systemImage: "exclamationmark.circle.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.orange)
                    .labelStyle(.titleAndIcon)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Add Floss Sheet

struct AddFlossToProjectSheet: View {
    let projectID: UUID
    @ObservedObject var store: FlossStore
    @Environment(\.dismiss) private var dismiss

    @State private var searchText = ""
    @State private var selectedType: FlossType? = nil

    private var filtered: [DMCFloss] {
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
                    AddFlossRow(floss: floss, projectID: projectID, store: store)
                }
                .listStyle(.plain)
            }
            .navigationTitle("Add Floss")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search by number or name")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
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
            .padding(.vertical, 10)
        }
        .background(.bar)
    }
}

struct AddFlossRow: View {
    let floss: DMCFloss
    let projectID: UUID
    @ObservedObject var store: FlossStore

    private var isAdded: Bool { store.isFloss(floss.code, inProject: projectID) }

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
                    .lineLimit(1)
            }

            Spacer()

            Button {
                if isAdded {
                    store.removeFloss(floss.code, from: projectID)
                } else {
                    store.addFloss(floss.code, to: projectID)
                }
            } label: {
                Image(systemName: isAdded ? "checkmark.circle.fill" : "plus.circle")
                    .font(.title2)
                    .foregroundStyle(isAdded ? .green : Color.accentColor)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
}
