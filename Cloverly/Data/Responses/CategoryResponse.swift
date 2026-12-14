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
    let emoji: String?
    let isDefault: Bool

    func toEntity() -> Category {
        Category(
            id: id,
            type: categoryType,
            name: categoryName,
            // 서버는 디폴트 카테고리의 emoji를 null로 주므로 클라 기본 이모지로 채운다.
            emoji: emoji ?? Category.defaultEmoji(id: id),
            isDefault: isDefault
        )
    }
}
