//
//  CategoryAPI.swift
//  Cloverly
//
//  Created by 이인호 on 12/14/26.
//

import Foundation
import Alamofire

final class CategoryAPI {
    let baseURL: String

    init() {
        self.baseURL = Bundle.main.infoDictionary?["BASE_URL"] as? String ?? ""
    }

    func getCategories() async throws -> [Category] {
        let url = "\(baseURL)/api/v1/categories"

        let responses = try await NetworkManager.shared.session.request(
                url,
                method: .get
            )
            .validate(statusCode: 200..<300)
            .serializingDecodable([CategoryResponse].self)
            .value

        return responses.map { $0.toEntity() }
    }

    func createCategory(_ request: CategoryCreateRequest) async throws {
        _ = try await NetworkManager.shared.session.request(
                "\(baseURL)/api/v1/categories",
                method: .post,
                parameters: request,
                encoder: JSONParameterEncoder.default
            )
            .validate(statusCode: 200..<300)
            .serializingData()
            .value
    }

    func updateCategory(id: Int, request: CategoryUpdateRequest) async throws {
        _ = try await NetworkManager.shared.session.request(
                "\(baseURL)/api/v1/categories/\(id)",
                method: .patch,
                parameters: request,
                encoder: JSONParameterEncoder.default
            )
            .validate(statusCode: 200..<300)
            .serializingData()
            .value
    }

    /// moveTo: 삭제 시 기존 내역을 재매핑할 카테고리 id (옵션)
    func deleteCategory(id: Int, moveTo: Int? = nil) async throws {
        var url = "\(baseURL)/api/v1/categories/\(id)"
        if let moveTo {
            url += "?moveTo=\(moveTo)"
        }

        _ = try await NetworkManager.shared.session.request(
                url,
                method: .delete
            )
            .validate(statusCode: 200..<300)
            .serializingData()
            .value
    }
}
