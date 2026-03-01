//
//  DetailsPresenter.swift
//  Posts
//
//  Created by admin on 01.03.2026.
//

import Foundation

protocol DetailsViewProtocol: AnyObject {
    func showPost(_ post: PostDetail, dateText: String)
    func showError(message: String, onRetry: @escaping () -> Void)
    func showLoading()
    func hideLoading()
}

protocol DetailsPresenterProtocol {
    func viewDidLoad()
}

class DetailsPresenter: DetailsPresenterProtocol {

    weak var view: DetailsViewProtocol?
    private let postId: Int
    private let apiService: APIServiceProtocol

    private lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMMM yyyy"
        return formatter
    }()

    init(postId: Int, apiService: APIServiceProtocol = APIService()) {
        self.postId = postId
        self.apiService = apiService
    }

    func viewDidLoad() {
        view?.showLoading()
        apiService.fetchPostDetail(id: postId) { [weak self] result in
            guard let self else { return }
            self.view?.hideLoading()
            switch result {
            case .success(let post):
                let date = Date(timeIntervalSince1970: TimeInterval(post.timeshamp))
                let dateText = self.dateFormatter.string(from: date)
                self.view?.showPost(post, dateText: dateText)
            case .failure(let error):
                self.view?.showError(message: error.localizedDescription) {
                    self.viewDidLoad()
                }
            }
        }
    }
}
