//
//  CategoryColor.swift
//  Cloverly
//
//  Created by 이인호 on 12/14/26.
//

import UIKit

/// 디폴트는 기존 에셋 컬러, 커스텀은 id 해시로 팔레트에서 결정론적 선택.
enum CategoryColor {

    // id → 에셋 컬러명
    private static let defaultAssetNames: [Int: String] = [
        1: "food", 2: "cafe", 3: "delivery", 4: "alcohol", 5: "transport",
        6: "subscription", 7: "dailyNecessity", 8: "beauty", 9: "hobby",
        10: "shopping", 11: "housing", 12: "health", 13: "selfDevelopment",
        14: "pet", 15: "other",
        16: "salary", 18: "sideIncome", 19: "allowance", 24: "other",
    ]

    // 커스텀 팔레트 (Flutter와 순서 동일)
    private static let palette: [UIColor] = [
        rgb(0xFF6B6B), rgb(0xFFA94D), rgb(0xFFD43B), rgb(0x94D82D),
        rgb(0x51CF66), rgb(0x20C997), rgb(0x22B8CF), rgb(0x4DABF7),
        rgb(0x748FFC), rgb(0x9775FA), rgb(0xDA77F2), rgb(0xF783AC),
    ]

    static func color(id: Int, isDefault: Bool) -> UIColor {
        if isDefault, let name = defaultAssetNames[id], let color = UIColor(named: name) {
            return color
        }
        return palette[paletteIndex(for: id)]
    }

    private static func paletteIndex(for id: Int) -> Int {
        let hashed = (UInt(bitPattern: id) &* 2654435761) & 0x7fff_ffff
        return Int(hashed) % palette.count
    }

    private static func rgb(_ hex: UInt) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
