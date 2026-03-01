//
//  DetailsViewController.swift
//  Posts
//
//  Created by admin on 01.03.2026.
//

import UIKit

class DetailsViewController: UIViewController, DetailsViewProtocol {

    private let presenter: DetailsPresenterProtocol
    private let activityIndicator = UIActivityIndicatorView(style: .large)

    private let scrollView = UIScrollView()
    private let stackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.spacing = 16
        return sv
    }()

    private let postImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        return iv
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .boldSystemFont(ofSize: 20)
        label.numberOfLines = 0
        label.textColor = .black
        return label
    }()

    private let textLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16)
        label.numberOfLines = 0
        label.textColor = .secondaryLabel
        return label
    }()

    private let likesLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        return label
    }()

    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        return label
    }()

    init(postId: Int) {
        let presenter = DetailsPresenter(postId: postId)
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
        presenter.view = self
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = L10n.Details.title
        view.backgroundColor = .white
        overrideUserInterfaceStyle = .light
        setupLayout()
        setupActivityIndicator()
        presenter.viewDidLoad()
    }

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        stackView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        scrollView.addSubview(stackView)

        postImageView.heightAnchor.constraint(equalTo: postImageView.widthAnchor, multiplier: 9.0 / 16.0).isActive = true

        let heartImageView = UIImageView(image: UIImage(systemName: "heart.fill"))
        heartImageView.tintColor = .systemRed
        heartImageView.contentMode = .scaleAspectFit
        heartImageView.setContentHuggingPriority(.required, for: .horizontal)

        let likesStack = UIStackView(arrangedSubviews: [heartImageView, likesLabel])
        likesStack.axis = .horizontal
        likesStack.spacing = 4
        likesStack.alignment = .center

        let spacer = UIView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let bottomRow = UIStackView(arrangedSubviews: [likesStack, spacer, dateLabel])
        bottomRow.axis = .horizontal
        bottomRow.alignment = .center

        let contentStack = UIStackView(arrangedSubviews: [titleLabel, textLabel, bottomRow])
        contentStack.axis = .vertical
        contentStack.spacing = 16
        contentStack.isLayoutMarginsRelativeArrangement = true
        contentStack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)

        stackView.addArrangedSubview(postImageView)
        stackView.addArrangedSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
        ])
    }

    private func setupActivityIndicator() {
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    func showPost(_ post: PostDetail, dateText: String) {
        titleLabel.text = post.title
        textLabel.text = post.text
        likesLabel.text = "\(post.likesCount)"
        dateLabel.text = dateText

        if let url = URL(string: post.postImage) {
            URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                guard let data, let image = UIImage(data: data) else { return }
                DispatchQueue.main.async {
                    self?.postImageView.image = image
                }
            }.resume()
        }
    }

    func showLoading() {
        scrollView.isHidden = true
        activityIndicator.startAnimating()
    }

    func hideLoading() {
        scrollView.isHidden = false
        activityIndicator.stopAnimating()
    }

    func showError(message: String, onRetry: @escaping () -> Void) {
        let alert = UIAlertController(title: L10n.Main.errorTitle, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: L10n.Main.retry, style: .default) { _ in
            onRetry()
        })
        alert.addAction(UIAlertAction(title: L10n.Main.cancel, style: .cancel))
        present(alert, animated: true)
    }
}
