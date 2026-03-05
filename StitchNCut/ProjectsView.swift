//
//  ProjectsView.swift
//  StitchNCut
//

import SwiftUI

struct ProjectsView: View {
    @ObservedObject var store: FlossStore
    @State private var showingNewProject = false
    @State private var newProjectName = ""

    var body: some View {
        NavigationStack {
            Group {
                if store.projects.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(store.projects) { project in
                            NavigationLink(destination: ProjectDetailView(project: project, store: store)) {
                                ProjectRow(project: project, store: store)
                            }
                        }
                        .onDelete { store.deleteProjects(at: $0) }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Projects")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        newProjectName = ""
                        showingNewProject = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                if !store.projects.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        EditButton()
                    }
                }
            }
            .alert("New Project", isPresented: $showingNewProject) {
                TextField("Project name", text: $newProjectName)
                Button("Create") {
                    let trimmed = newProjectName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmed.isEmpty {
                        store.addProject(name: trimmed)
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Enter a name for your new project.")
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView(
            "No Projects Yet",
            systemImage: "folder",
            description: Text("Tap + to create your first project and start organizing your floss.")
        )
    }
}

struct ProjectRow: View {
    let project: Project
    @ObservedObject var store: FlossStore

    var body: some View {
        HStack(spacing: 12) {
            // Color swatch strip of first few floss colors
            FlossStripView(codes: project.flossCodes, store: store)

            VStack(alignment: .leading, spacing: 3) {
                Text(project.name)
                    .font(.headline)
                Text(project.flossCodes.isEmpty
                     ? "No floss added"
                     : "\(project.flossCodes.count) color\(project.flossCodes.count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct FlossStripView: View {
    let codes: [String]
    @ObservedObject var store: FlossStore

    private var previewFloss: [DMCFloss] {
        Array(codes.prefix(5).compactMap { code in
            store.allFloss.first { $0.code == code }
        })
    }

    var body: some View {
        HStack(spacing: 2) {
            if previewFloss.isEmpty {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(.systemGray5))
                    .frame(width: 44, height: 44)
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundStyle(.tertiary)
                    }
            } else {
                HStack(spacing: 2) {
                    ForEach(previewFloss) { floss in
                        Rectangle()
                            .fill(floss.color)
                    }
                }
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(.systemGray4), lineWidth: 0.5))
            }
        }
    }
}
