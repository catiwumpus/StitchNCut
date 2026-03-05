//
//  FlossStore.swift
//  StitchNCut
//

import Combine
import SwiftUI

class FlossStore: ObservableObject {

    @Published var inventory: [String: Int] = [:] {
        didSet { save("inventory", value: inventory) }
    }

    @Published var shoppingList: Set<String> = [] {
        didSet { save("shoppingList", value: Array(shoppingList)) }
    }

    @Published var projects: [Project] = [] {
        didSet { save("projects", value: projects) }
    }

    let allFloss: [DMCFloss] = DMCFlossData.all

    var inventoryFloss: [DMCFloss] {
        allFloss.filter { inventory[$0.code, default: 0] > 0 }
                .sorted { sortKey($0) < sortKey($1) }
    }

    var shoppingFloss: [DMCFloss] {
        allFloss.filter { shoppingList.contains($0.code) }
                .sorted { sortKey($0) < sortKey($1) }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: "inventory"),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            inventory = decoded
        }
        if let data = UserDefaults.standard.data(forKey: "shoppingList"),
           let decoded = try? JSONDecoder().decode([String].self, from: data) {
            shoppingList = Set(decoded)
        }
        if let data = UserDefaults.standard.data(forKey: "projects"),
           let decoded = try? JSONDecoder().decode([Project].self, from: data) {
            projects = decoded
        }
    }

    // MARK: - Projects

    @discardableResult
    func addProject(name: String) -> Project {
        let project = Project(name: name)
        projects.append(project)
        return project
    }

    func deleteProjects(at offsets: IndexSet) {
        projects.remove(atOffsets: offsets)
    }

    func floss(in project: Project) -> [DMCFloss] {
        project.flossCodes.compactMap { code in allFloss.first { $0.code == code } }
    }

    func addFloss(_ code: String, to projectID: UUID) {
        guard let i = projects.firstIndex(where: { $0.id == projectID }),
              !projects[i].flossCodes.contains(code) else { return }
        projects[i].flossCodes.append(code)
    }

    func removeFloss(_ code: String, from projectID: UUID) {
        guard let i = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[i].flossCodes.removeAll { $0 == code }
    }

    func isFloss(_ code: String, inProject projectID: UUID) -> Bool {
        projects.first(where: { $0.id == projectID })?.flossCodes.contains(code) ?? false
    }

    func renameProject(_ projectID: UUID, to newName: String) {
        guard let i = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[i].name = newName
    }

    func quantity(for code: String) -> Int {
        inventory[code, default: 0]
    }

    func increment(_ code: String) {
        inventory[code, default: 0] += 1
    }

    func decrement(_ code: String) {
        let q = inventory[code, default: 0]
        if q <= 1 { inventory.removeValue(forKey: code) }
        else { inventory[code] = q - 1 }
    }

    func removeFromInventory(_ code: String) {
        inventory.removeValue(forKey: code)
    }

    func toggleShoppingList(_ code: String) {
        if shoppingList.contains(code) {
            shoppingList.remove(code)
        } else {
            shoppingList.insert(code)
        }
    }

    func isOnShoppingList(_ code: String) -> Bool {
        shoppingList.contains(code)
    }

    /// Marks all shopping list items as purchased: adds 1 to inventory and clears the list.
    func markAllPurchased() {
        for code in shoppingList {
            inventory[code, default: 0] += 1
        }
        shoppingList.removeAll()
    }

    func shareShoppingList() -> String {
        let items = shoppingFloss.map { "DMC \($0.code) – \($0.name)" }
        return "Shopping List:\n" + items.joined(separator: "\n")
    }

    private func save<T: Encodable>(_ key: String, value: T) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func sortKey(_ floss: DMCFloss) -> String {
        let code = floss.code
        if let n = Int(code) {
            return String(format: "%08d", n)
        }
        return code
    }
}
