//
//  MovieCell.swift
//  TMDbDemoApp
//
//  Created by 3Embed on 20/11/25.
//

import UIKit

class MovieCell: UICollectionViewCell {
    static let reuseId = "MovieCell"

    private let imageView = UIImageView()
    private let titleLabel = UILabel()
    private let ratingLabel = UILabel()
    private let favButton = UIButton(type: .system)

    var onFavTapped: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    required init?(coder: NSCoder) { fatalError() }

    private func setup() {
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        titleLabel.numberOfLines = 2
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        ratingLabel.font = .systemFont(ofSize: 12)
        ratingLabel.translatesAutoresizingMaskIntoConstraints = false
        favButton.setTitle("♡", for: .normal)
        favButton.translatesAutoresizingMaskIntoConstraints = false
        favButton.addTarget(self, action: #selector(favTapped), for: .touchUpInside)

        contentView.addSubview(imageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(ratingLabel)
        contentView.addSubview(favButton)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.heightAnchor.constraint(equalTo: contentView.widthAnchor, multiplier: 1.5),

            titleLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 6),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 6),
            titleLabel.trailingAnchor.constraint(equalTo: favButton.leadingAnchor, constant: -6),

            ratingLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            ratingLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 6),

            favButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            favButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6),
            favButton.widthAnchor.constraint(equalToConstant: 36)
        ])
    }

    @objc private func favTapped() { onFavTapped?() }

    func configure(with movie: Movie, favorited: Bool) {
        titleLabel.text = movie.title
        ratingLabel.text = String(format: "⭐️ %.1f", movie.voteAverage)
        favButton.setTitle(favorited ? "❤️" : "♡", for: .normal)
        if let url = movie.posterURL {
            ImageCache.shared.image(url: url) { img in
                DispatchQueue.main.async { self.imageView.image = img }
            }
        } else { imageView.image = nil }
    }
}

