//
//  HomeViewModel.swift
//  TMDbDemoApp
//
//  Created by 3Embed on 20/11/25.
//

import Foundation

class HomeViewModel {
    private(set) var movies: [Movie] = []
    private(set) var favorites = FavoritesStore.shared.favorites

    var onReload: (() -> Void)?
    var onError: ((String) -> Void)?

    func loadPopular() {
        TMDBClient.shared.fetchPopular { [weak self] res in
            switch res {
            case .success(let list):
                self?.movies = list
                DispatchQueue.main.async { self?.onReload?() }
            case .failure(let err):
                self?.onError?(err.localizedDescription)
            }
        }
    }

    func search(_ text: String) {
        TMDBClient.shared.searchMovies(query: text) { [weak self] res in
            switch res {
            case .success(let list):
                self?.movies = list
                DispatchQueue.main.async { self?.onReload?() }
            case .failure(let err):
                self?.onError?(err.localizedDescription)
            }
        }
    }

    func toggleFavorite(_ id: Int) {
        if favorites.contains(id) { favorites.remove(id) }
        else { favorites.insert(id) }
        FavoritesStore.shared.favorites = favorites
    }
}
