//
//  APIService.swift
//  Posts
//
//  Created by admin on 01.03.2026.
//

import Foundation


protocol APIServiceProtocol {
    func fetchPosts(completion: @escaping (Result<[PostPreview], Error>) -> Void)
    func fetchPostDetail(id: Int, completion: @escaping (Result<PostDetail, Error>) -> Void)
}

class APIService: APIServiceProtocol {

    private let baseURL = "https://raw.githubusercontent.com/anton-natife/jsons/master/api"
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchPosts(completion: @escaping (Result<[PostPreview], Error>) -> Void) {
        request(url: "\(baseURL)/main.json") { (result: Result<PostsResponse, Error>) in
            completion(result.map { $0.posts })
        }
    }

    func fetchPostDetail(id: Int, completion: @escaping (Result<PostDetail, Error>) -> Void) {
        request(url: "\(baseURL)/posts/\(id).json") { (result: Result<PostDetailResponse, Error>) in
            completion(result.map { $0.post })
        }
    }

    private func request<T: Decodable>(url: String, completion: @escaping (Result<T, Error>) -> Void) {
        guard let url = URL(string: url) else { return }

        session.dataTask(with: url) { data, _, error in
            if let error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            guard let data else { return }
            do {
                let decoded = try JSONDecoder().decode(T.self, from: data)
                DispatchQueue.main.async { completion(.success(decoded)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }.resume()
    }
}
