//
//  ViewController.swift
//  Posts
//
//  Created by admin on 01.03.2026.
//

import UIKit

private enum Section: Hashable, Sendable { case main }

class PostsViewController: UIViewController, PostsViewProtocol {
    
    
    private let sortButton: UIButton = UIButton()
    private let presenter: PostsPresenterProtocol
    private var collectionView: UICollectionView!
    private var dataSource: UICollectionViewDiffableDataSource<Section, PostPreview>!
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    
    init(presenter: PostsPresenterProtocol = PostsPresenter()) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        (presenter as? PostsPresenter)?.view = self
        title = L10n.Main.title
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.black]
        navigationController?.navigationBar.largeTitleTextAttributes = [.foregroundColor: UIColor.black]
        view.backgroundColor = .white
        overrideUserInterfaceStyle = .light
        setupCollectionView()
        setupDataSource()
        setupActivityIndicator()
        presenter.viewDidLoad()
    }
    
    private func setupCollectionView() {
        var config = UICollectionLayoutListConfiguration(appearance: .plain)
        config.showsSeparators = true
        let layout = UICollectionViewCompositionalLayout.list(using: config)
        
        collectionView = UICollectionView(frame: view.bounds, collectionViewLayout: layout)
        collectionView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        collectionView.delegate = self
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: sortButton)
        sortButton.setTitle("Sort", for: .normal)
        sortButton.addAction(UIAction { [weak self] _ in
            self?.presenter.sort()
        }, for: .allTouchEvents)
        sortButton.backgroundColor = .blue
        sortButton.contentEdgeInsets = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        view.addSubview(collectionView)
    }
    
    private func setupDataSource() {
        let cellRegistration = UICollectionView.CellRegistration<PostCell, PostPreview> { [weak self] cell, indexPath, post in
            guard let self else { return }
            let isExpanded = self.presenter.isExpanded(postId: post.postId)
            let dateText = self.presenter.formattedDate(from: post.timeshamp)
            cell.configure(with: post, isExpanded: isExpanded, dateText: dateText)
            cell.onExpandToggle = { [weak self] in
                self?.presenter.toggleExpand(postId: post.postId)
            }
        }
        
        dataSource = UICollectionViewDiffableDataSource<Section, PostPreview>(collectionView: collectionView) { collectionView, indexPath, post in
            collectionView.dequeueConfiguredReusableCell(using: cellRegistration, for: indexPath, item: post)
        }
    }
    
    private func setupActivityIndicator() {
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }
    
    func showPosts(_ posts: [PostPreview]) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, PostPreview>()
        snapshot.appendSections([.main])
        snapshot.appendItems(posts)
        dataSource.apply(snapshot, animatingDifferences: false)
    }
    
    func reloadPost(at index: Int) {
        guard let post = dataSource.itemIdentifier(for: IndexPath(item: index, section: 0)) else { return }
        var snapshot = dataSource.snapshot()
        snapshot.reconfigureItems([post])
        dataSource.apply(snapshot, animatingDifferences: true)
    }
    
    func showLoading() {
        activityIndicator.startAnimating()
    }
    
    func hideLoading() {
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

extension PostsViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        guard let post = dataSource.itemIdentifier(for: indexPath) else { return }
        let detailsVC = DetailsViewController(postId: post.postId)
        navigationController?.pushViewController(detailsVC, animated: true)
    }
}
