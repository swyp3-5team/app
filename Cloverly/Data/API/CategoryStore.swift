//
//  CategoryStore.swift
//  Cloverly
//
//  Created by 이인호 on 12/14/26.
//

import UIKit
import RxSwift
import RxCocoa

/// 카테고리 공유 캐시 (여러 화면이 구독). 싱글톤.
final class CategoryStore: @unchecked Sendable {
    static let shared = CategoryStore()
    private init() {}

    private let api = CategoryAPI()

    let categories = BehaviorRelay<[Category]>(value: [])
    let errorRelay = PublishRelay<AppError>()

    private let lock = NSLock()
    private var isLoading = false

    // MARK: - 로드

    func load() {
        let shouldLoad: Bool = lock.withLock {
            if isLoading { return false }
            isLoading = true
            return true
        }
        guard shouldLoad else { return }

        Task {
            defer { lock.withLock { isLoading = false } }
            do {
                let list = try await api.getCategories()
                categories.accept(list)
            } catch {
                errorRelay.accept(AppError.from(error))
            }
        }
    }

    func reload() async throws {
        let list = try await api.getCategories()
        categories.accept(list)
    }

    // MARK: - Mutation (성공 후 재로드)

    func create(_ request: CategoryCreateRequest) async throws {
        try await api.createCategory(request)
        try await reload()
    }

    func update(id: Int, _ request: CategoryUpdateRequest) async throws {
        try await api.updateCategory(id: id, request: request)
        try await reload()
    }

    func delete(id: Int, moveTo: Int? = nil) async throws {
        try await api.deleteCategory(id: id, moveTo: moveTo)
        try await reload()
    }

    // MARK: - 조회 헬퍼

    func category(id: Int) -> Category? {
        categories.value.first { $0.id == id }
    }

    func emoji(id: Int) -> String {
        category(id: id)?.emoji ?? "💭"
    }

    func name(id: Int) -> String {
        category(id: id)?.name ?? "기타"
    }

    func fullDisplay(id: Int) -> String {
        "\(emoji(id: id)) \(name(id: id))"
    }

    func color(id: Int) -> UIColor {
        CategoryColor.color(id: id)
    }

    func isIncome(id: Int) -> Bool {
        category(id: id)?.type == .income
    }

    var expenseCategories: [Category] {
        categories.value.filter { $0.type == .expense }
    }

    var incomeCategories: [Category] {
        categories.value.filter { $0.type == .income }
    }
}
