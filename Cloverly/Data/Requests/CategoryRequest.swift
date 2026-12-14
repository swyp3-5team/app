//
//  CategoryRequest.swift
//  Cloverly
//
//  Created by 이인호 on 12/14/26.
//

import Foundation

/// POST /api/v1/categories — 커스텀 카테고리 생성
struct CategoryCreateRequest: nonisolated Encodable {
    let name: String
    let type: CategoryType
    let emoji: String
}

/// PATCH /api/v1/categories/{id} — 이름/이모지 수정
struct CategoryUpdateRequest: nonisolated Encodable {
    let name: String
    let emoji: String
}
