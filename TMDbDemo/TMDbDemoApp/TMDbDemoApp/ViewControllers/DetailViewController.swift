//
//  DetailViewController.swift
//  TMDbDemoApp
//
//  Created by 3Embed on 20/11/25.
//

import UIKit

class DetailViewController: UIViewController {
    private let scroll = UIScrollView()
    private let stack = UIStackView()
    private let posterImageView = UIImageView()
    private let titleLabel = UILabel()
    private let ratingLabel = UILabel()
    private let runtimeLabel = UILabel()
    private let genresLabel = UILabel()
    private let overviewLabel = UILabel()
    private let favButton = UIButton(type: .system)

    private var trailerPlayer: YouTubePlayerView?

    var movieId: Int
    var isFavorited: Bool = false {
        didSet { updateFav() }
    }
    var onFavoriteChange: ((Bool)->Void)?

    init(movieId: Int) {
        self.movieId = movieId
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        configureViews()
        fetchDetails()
    }

    private func configureViews() {
        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        posterImageView.translatesAutoresizingMaskIntoConstraints = false
        posterImageView.heightAnchor.constraint(equalToConstant: 300).isActive = true
        posterImageView.contentMode = .scaleAspectFill
        posterImageView.clipsToBounds = true

        titleLabel.font = .systemFont(ofSize: 22, weight: .bold)
        titleLabel.numberOfLines = 0

        ratingLabel.font = .systemFont(ofSize: 14)
        runtimeLabel.font = .systemFont(ofSize: 14)
        genresLabel.font = .systemFont(ofSize: 14)
        overviewLabel.font = .systemFont(ofSize: 16)
        overviewLabel.numberOfLines = 0

        favButton.setTitle("♡", for: .normal)
        favButton.addTarget(self, action: #selector(toggleFav), for: .touchUpInside)

        view.addSubview(scroll)
        scroll.addSubview(stack)

        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stack.topAnchor.constraint(equalTo: scroll.topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: -12),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor, constant: -12),
            stack.widthAnchor.constraint(equalTo: scroll.widthAnchor, constant: -24)
        ])

        stack.addArrangedSubview(posterImageView)
        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(ratingLabel)
        stack.addArrangedSubview(runtimeLabel)
        stack.addArrangedSubview(genresLabel)
        stack.addArrangedSubview(overviewLabel)

        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: favButton)
    }

    private func updateFav() {
        favButton.setTitle(isFavorited ? "❤️" : "♡", for: .normal)
    }

    @objc private func toggleFav() {
        isFavorited.toggle()
        onFavoriteChange?(isFavorited)
        updateFav()
    }

    private func fetchDetails() {
        TMDBClient.shared.fetchMovieDetail(id: movieId) { [weak self] res in
            switch res {
            case .success(let detail):
                DispatchQueue.main.async { self?.populate(detail) }
                TMDBClient.shared.fetchVideos(id: self!.movieId) { vidsRes in
                    switch vidsRes {
                    case .success(let vids):
                        DispatchQueue.main.async { self?.loadFirstYouTube(vids) }
                    case .failure: break
                    }
                }
            case .failure(let err): print(err)
            }
        }
    }

    private func populate(_ d: MovieDetail) {
        titleLabel.text = d.title
        ratingLabel.text = String(format: "⭐️ %.1f", d.voteAverage)
        runtimeLabel.text = d.runtime.map { "⏱ \($0) min" } ?? ""
        genresLabel.text = d.genres.map { $0.name }.joined(separator: ", ")
        overviewLabel.text = d.overview

        if let url = d.posterURL {
            ImageCache.shared.image(url: url) { img in
                DispatchQueue.main.async { self.posterImageView.image = img }
            }
        }
    }

    // MARK: - Load YouTube Trailer using YouTubePlayerView
    private func loadFirstYouTube(_ videos: [Video]) {

        guard let first = videos.first(where: {
            $0.site.lowercased() == "youtube" &&
            $0.type.lowercased().contains("trailer")
        }) ?? videos.first else { return }

        let key = first.key

        let player = YouTubePlayerView(frame: .zero, videoID: key)
        player.translatesAutoresizingMaskIntoConstraints = false
        player.heightAnchor.constraint(equalToConstant: 220).isActive = true

        stack.insertArrangedSubview(player, at: 0)
    }

}
