//
//  CategoryResponse.swift
//  Cloverly
//
//  Created by 이인호 on 12/14/26.
//

import Foundation

struct CategoryResponse: nonisolated Decodable {
    let id: Int
    let categoryType: CategoryType
    let categoryName: String
    let emoji: String
    let isDefault: Bool

    func toEntity() -> Category {
        Category(
            id: id,
            type: categoryType,
            name: categoryName,
            emoji: emoji,
            isDefault: isDefault
        )
    }
}
