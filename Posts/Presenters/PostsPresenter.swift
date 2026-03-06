//
//  PostsPresenter.swift
//  Posts
//
//  Created by admin on 01.03.2026.
//

import Foundation

protocol PostsViewProtocol: AnyObject {
    func showPosts(_ posts: [PostPreview])
    func showError(message: String, onRetry: @escaping () -> Void)
    func reloadPost(at index: Int)
    func showLoading()
    func hideLoading()
}

protocol PostsPresenterProtocol {
    func viewDidLoad()
    func isExpanded(postId: Int) -> Bool
    func toggleExpand(postId: Int)
    func formattedDate(from timestamp: Int) -> String
    func sort()
    var posts: [PostPreview] { get }
}

class PostsPresenter: PostsPresenterProtocol {

    weak var view: PostsViewProtocol?
    private let apiService: APIServiceProtocol
    private(set) var posts: [PostPreview] = []
    private var expandedPostIds: Set<Int> = []

    private lazy var relativeDateFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter
    }()

    init(apiService: APIServiceProtocol = APIService()) {
        self.apiService = apiService
    }

    func viewDidLoad() {
        view?.showLoading()
        apiService.fetchPosts { [weak self] result in
            self?.view?.hideLoading()
            
            switch result {
            case .success(let posts):
                self?.posts = posts
                self?.view?.showPosts(posts)
            case .failure(let error):
                self?.view?.showError(message: error.localizedDescription) {
                    self?.viewDidLoad()
                }
            }
        }
    }

    func isExpanded(postId: Int) -> Bool {
        expandedPostIds.contains(postId)
    }

    func toggleExpand(postId: Int) {
        if expandedPostIds.contains(postId) {
            expandedPostIds.remove(postId)
        } else {
            expandedPostIds.insert(postId)
        }
        guard let index = posts.firstIndex(where: { $0.postId == postId }) else { return }
        view?.reloadPost(at: index)
    }

    func formattedDate(from timestamp: Int) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp))
        return relativeDateFormatter.localizedString(for: date, relativeTo: .now)
    }
    
    func sort() {
        posts.sort { $0.likesCount > $1.likesCount }
        view?.showPosts(posts)
    }
}
