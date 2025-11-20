//
//  DetailViewModel.swift
//  TMDbDemoApp
//
//  Created by 3Embed on 20/11/25.
//

import Foundation

class DetailViewModel {
    let movieId: Int

    var detail: MovieDetail?
    var videos: [Video] = []
    var isFavorited: Bool {
        FavoritesStore.shared.favorites.contains(movieId)
    }

    var onReload: (() -> Void)?
    var onVideoLoaded: (() -> Void)?

    init(movieId: Int) {
        self.movieId = movieId
    }

    func loadDetails() {
        TMDBClient.shared.fetchMovieDetail(id: movieId) { [weak self] res in
            if case .success(let d) = res {
                self?.detail = d
                DispatchQueue.main.async { self?.onReload?() }
            }
        }

        TMDBClient.shared.fetchVideos(id: movieId) { [weak self] res in
            if case .success(let v) = res {
                self?.videos = v
                DispatchQueue.main.async { self?.onVideoLoaded?() }
            }
        }
    }

    func toggleFavorite() {
        if FavoritesStore.shared.favorites.contains(movieId) {
            FavoritesStore.shared.favorites.remove(movieId)
        } else {
            FavoritesStore.shared.favorites.insert(movieId)
        }

    }
}
