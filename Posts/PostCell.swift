//
//  PostCell.swift
//  Posts
//
//  Created by admin on 01.03.2026.
//

import UIKit

class PostCell: UICollectionViewCell {
    
    static let reuseIdentifier = "PostCell"
    
    private let titleLabel = UILabel()
    private let previewLabel = UILabel()
    private let heartImageView = UIImageView()
    private let likesLabel = UILabel()
    private let dateLabel = UILabel()
    private let expandButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = .black
        config.baseForegroundColor = .white
        config.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16)
        config.cornerStyle = .medium
        let button = UIButton(configuration: config)
        return button
    }()
    
    var onExpandToggle: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        titleLabel.font = .boldSystemFont(ofSize: 17)
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        previewLabel.font = .systemFont(ofSize: 15)
        previewLabel.textColor = .secondaryLabel
        previewLabel.numberOfLines = 2
        previewLabel.translatesAutoresizingMaskIntoConstraints = false
        
        heartImageView.image = UIImage(systemName: "heart.fill")
        heartImageView.tintColor = .systemRed
        heartImageView.translatesAutoresizingMaskIntoConstraints = false
        heartImageView.setContentHuggingPriority(.required, for: .horizontal)
        
        likesLabel.font = .systemFont(ofSize: 13)
        likesLabel.textColor = .secondaryLabel
        likesLabel.translatesAutoresizingMaskIntoConstraints = false
        likesLabel.setContentHuggingPriority(.required, for: .horizontal)
        
        dateLabel.font = .systemFont(ofSize: 13)
        dateLabel.textColor = .secondaryLabel
        dateLabel.textAlignment = .right
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        
        expandButton.translatesAutoresizingMaskIntoConstraints = false
        expandButton.addAction(UIAction { [weak self] _ in
            self?.onExpandToggle?()
        }, for: .touchUpInside)
        

        let infoStack = UIStackView(arrangedSubviews: [heartImageView, likesLabel, dateLabel])
        infoStack.axis = .horizontal
        infoStack.spacing = 4
        infoStack.alignment = .center
        infoStack.translatesAutoresizingMaskIntoConstraints = false

        let mainStack = UIStackView(arrangedSubviews: [titleLabel, previewLabel, infoStack, expandButton])
        mainStack.axis = .vertical
        mainStack.spacing = 8
        mainStack.alignment = .fill
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(mainStack)

        NSLayoutConstraint.activate([
            heartImageView.widthAnchor.constraint(equalToConstant: 16),
            heartImageView.heightAnchor.constraint(equalToConstant: 16),

            mainStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            mainStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            mainStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
        ])
    }

    func configure(with post: PostPreview, isExpanded: Bool, dateText: String) {
        titleLabel.text = post.title
        previewLabel.text = post.previewText
        previewLabel.numberOfLines = isExpanded ? 0 : 2
        likesLabel.text = "\(post.likesCount)"
        dateLabel.text = dateText

        let needsExpand = textExceedsTwoLines(post.previewText)
        expandButton.isHidden = !needsExpand && !isExpanded
        expandButton.setTitle(isExpanded ? L10n.Main.collapse : L10n.Main.expand, for: .normal)
    }

    private func textExceedsTwoLines(_ text: String) -> Bool {
        let maxWidth = contentView.bounds.width - 32 // 16pt padding on each side
        guard maxWidth > 0 else { return true }
        let boundingRect = (text as NSString).boundingRect(
            with: CGSize(width: maxWidth, height: .greatestFiniteMagnitude),
            options: .usesLineFragmentOrigin,
            attributes: [.font: previewLabel.font!],
            context: nil
        )
        let lineHeight = previewLabel.font.lineHeight
        return boundingRect.height > lineHeight * 2 + 1
    }
}
