//
//  Category.swift
//  Cloverly
//
//  Created by 이인호 on 12/14/26.
//

import Foundation

enum CategoryType: String, nonisolated Codable {
    case expense = "EXPENSE"
    case income = "INCOME"
}

struct Category: nonisolated Identifiable, Equatable {
    let id: Int
    let type: CategoryType
    let name: String
    let emoji: String
    let isDefault: Bool
}
