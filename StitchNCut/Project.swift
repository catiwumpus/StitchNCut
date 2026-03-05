//
//  Project.swift
//  StitchNCut
//

import Foundation

struct Project: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var flossCodes: [String] = []
    var dateCreated: Date = Date()
}
