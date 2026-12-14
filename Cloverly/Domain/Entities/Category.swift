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

    var fullDisplay: String { "\(emoji) \(name)" }
}

extension Category {
    /// 서버가 디폴트 카테고리의 emoji를 null로 주므로 클라가 id로 기본 이모지를 채운다.
    static func defaultEmoji(id: Int) -> String {
        defaultEmojis[id] ?? "💭"
    }

    private static let defaultEmojis: [Int: String] = [
        1: "🍚", 2: "🍰", 3: "🛵", 4: "🍷", 5: "🚌", 6: "📱", 7: "🧹",
        8: "💄", 9: "🧶", 10: "🛍️", 11: "🏠", 12: "💪", 13: "📚", 14: "🐶",
        15: "💭", 17: "📊",
        16: "💸", 18: "✨", 19: "💰", 20: "📈", 21: "💼", 22: "🎁", 24: "💭",
    ]
}
