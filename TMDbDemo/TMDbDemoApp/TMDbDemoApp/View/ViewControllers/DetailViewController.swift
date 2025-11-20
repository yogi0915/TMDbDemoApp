//
//  DetailViewController.swift
//  TMDbDemoApp
//
//  Created by 3Embed on 20/11/25.
//

import UIKit

class DetailViewController: UIViewController {

    private let viewModel: DetailViewModel
    private let scroll = UIScrollView()
    private let stack = UIStackView()

    init(movieId: Int) {
        self.viewModel = DetailViewModel(movieId: movieId)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindVM()
        viewModel.loadDetails()
    }

    private func bindVM() {
        viewModel.onReload = { [weak self] in
            self?.updateUI()
        }

        viewModel.onVideoLoaded = { [weak self] in
            self?.addYouTubePlayer()
        }
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scroll)
        scroll.addSubview(stack)

        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stack.topAnchor.constraint(equalTo: scroll.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            stack.widthAnchor.constraint(equalTo: scroll.widthAnchor, constant: -32)
        ])
    }

    private func updateUI() {
        guard let d = viewModel.detail else { return }

        let titleLabel = UILabel()
        titleLabel.font = .boldSystemFont(ofSize: 22)
        titleLabel.text = d.title

        let rating = UILabel()
        rating.text = "⭐️ \(d.voteAverage)"

        let genres = UILabel()
        genres.text = d.genres.map(\.name).joined(separator: ", ")

        let overview = UILabel()
        overview.text = d.overview
        overview.numberOfLines = 0

        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(rating)
        stack.addArrangedSubview(genres)
        stack.addArrangedSubview(overview)
    }

    private func addYouTubePlayer() {
        guard let trailer = viewModel.videos.first(where: { $0.site == "YouTube" }) else { return }
        let player = YouTubePlayerView(videoID: trailer.key)
        player.heightAnchor.constraint(equalToConstant: 220).isActive = true
        stack.insertArrangedSubview(player, at: 0)
    }
}
