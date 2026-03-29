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

    /// Codes mapped to quantity needed to purchase.
    @Published var shoppingList: [String: Int] = [:] {
        didSet { save("shoppingList", value: shoppingList) }
    }

    /// Codes mapped to quantity purchased but not yet moved to collection.
    @Published var purchasedList: [String: Int] = [:] {
        didSet { save("purchasedList", value: purchasedList) }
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
        allFloss.filter { shoppingList[$0.code] != nil }
                .sorted { sortKey($0) < sortKey($1) }
    }

    var purchasedFloss: [DMCFloss] {
        allFloss.filter { purchasedList[$0.code] != nil }
                .sorted { sortKey($0) < sortKey($1) }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: "inventory"),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            inventory = decoded
        }
        // Migrate from old Set<String> format if needed
        if let data = UserDefaults.standard.data(forKey: "shoppingList") {
            if let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
                shoppingList = decoded
            } else if let decoded = try? JSONDecoder().decode([String].self, from: data) {
                shoppingList = Dictionary(uniqueKeysWithValues: decoded.map { ($0, 1) })
            }
        }
        if let data = UserDefaults.standard.data(forKey: "purchasedList"),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            purchasedList = decoded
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

    // MARK: - Inventory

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

    // MARK: - Shopping List

    func toggleShoppingList(_ code: String) {
        if shoppingList[code] != nil {
            shoppingList.removeValue(forKey: code)
        } else {
            shoppingList[code] = 1
        }
    }

    func isOnShoppingList(_ code: String) -> Bool {
        shoppingList[code] != nil
    }

    func shoppingQuantity(for code: String) -> Int {
        shoppingList[code, default: 0]
    }

    /// Sets the quantity needed for a shopping list item. Removes it if qty <= 0.
    func setShoppingQuantity(_ code: String, qty: Int) {
        if qty <= 0 {
            shoppingList.removeValue(forKey: code)
        } else {
            shoppingList[code] = qty
        }
    }

    /// Moves a partial quantity to the purchased section, leaving the remainder in the shopping list.
    func markPartialPurchased(_ code: String, qty: Int) {
        let needed = shoppingList[code, default: 0]
        let toMark = min(max(qty, 0), needed)
        guard toMark > 0 else { return }
        purchasedList[code, default: 0] += toMark
        let remaining = needed - toMark
        if remaining <= 0 {
            shoppingList.removeValue(forKey: code)
        } else {
            shoppingList[code] = remaining
        }
    }

    /// Moves the full needed quantity for one item to the purchased section.
    func markItemPurchased(_ code: String) {
        guard let qty = shoppingList[code] else { return }
        purchasedList[code, default: 0] += qty
        shoppingList.removeValue(forKey: code)
    }

    /// Moves all shopping list items to the purchased section.
    func markAllPurchased() {
        for (code, qty) in shoppingList {
            purchasedList[code, default: 0] += qty
        }
        shoppingList.removeAll()
    }

    // MARK: - Purchased List

    func purchasedQuantity(for code: String) -> Int {
        purchasedList[code, default: 0]
    }

    /// Adds the purchased quantity to the inventory and removes the item from the purchased list.
    func moveToCollection(_ code: String) {
        guard let qty = purchasedList[code] else { return }
        inventory[code, default: 0] += qty
        purchasedList.removeValue(forKey: code)
    }

    /// Moves all purchased items to the inventory collection.
    func moveAllToCollection() {
        for (code, qty) in purchasedList {
            inventory[code, default: 0] += qty
        }
        purchasedList.removeAll()
    }

    func removeFromPurchased(_ code: String) {
        purchasedList.removeValue(forKey: code)
    }

    // MARK: - Persistence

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
