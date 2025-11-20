//
//  HomeViewController.swift
//  TMDbDemoApp
//
//  Created by 3Embed on 20/11/25.
//

import UIKit

class HomeViewController: UIViewController {
    private var collectionView: UICollectionView!
    private var movies: [Movie] = []
    private var favorites: Set<Int> = []
    private let searchController = UISearchController(searchResultsController: nil)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Popular"
        view.backgroundColor = .systemBackground
        configureCollectionView()
        configureSearch()
        loadFavorites()
        fetchPopular()
    }

    private func configureCollectionView() {
        let layout = UICollectionViewFlowLayout()
        let padding: CGFloat = 16
        let columns: CGFloat = 2
        let w = (view.bounds.width - (padding * (columns + 1))) / columns
        layout.itemSize = CGSize(width: w, height: w * 1.9)
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 10, left: 15, bottom: 0, right: 15)

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.register(MovieCell.self, forCellWithReuseIdentifier: MovieCell.reuseId)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = .systemBackground

        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func configureSearch() {
        searchController.searchBar.delegate = self
        searchController.obscuresBackgroundDuringPresentation = false
        navigationItem.searchController = searchController
    }

    private func fetchPopular() {
        TMDBClient.shared.fetchPopular { [weak self] result in
            switch result {
            case .success(let ms):
                self?.movies = ms
                DispatchQueue.main.async { self?.collectionView.reloadData() }
            case .failure(let err):
                print(err)
            }
        }
    }

    private func loadFavorites() {
        let arr = UserDefaults.standard.array(forKey: "favorites") as? [Int] ?? []
        favorites = Set(arr)
    }
    private func saveFavorites() {
        UserDefaults.standard.set(Array(favorites), forKey: "favorites")
    }
}

extension HomeViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { movies.count }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let m = movies[indexPath.item]
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: MovieCell.reuseId, for: indexPath) as? MovieCell else {
            return UICollectionViewCell()
        }
        cell.configure(with: m, favorited: favorites.contains(m.id))
        cell.onFavTapped = { [weak self] in
            guard let self = self else { return }
            if self.favorites.contains(m.id) { self.favorites.remove(m.id) } else { self.favorites.insert(m.id) }
            self.saveFavorites()
            collectionView.reloadItems(at: [indexPath])
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let m = movies[indexPath.item]
        let vc = DetailViewController(movieId: m.id)
        vc.isFavorited = favorites.contains(m.id)
        vc.onFavoriteChange = { [weak self] newState in
            guard let self = self else { return }
            if newState { self.favorites.insert(m.id) } else { self.favorites.remove(m.id) }
            self.saveFavorites()
            DispatchQueue.main.async { self.collectionView.reloadItems(at: [indexPath]) }
        }
        navigationController?.pushViewController(vc, animated: true)
    }
}

extension HomeViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        guard let q = searchBar.text, !q.isEmpty else { return }
        TMDBClient.shared.searchMovies(query: q) { [weak self] res in
            switch res {
            case .success(let ms):
                self?.movies = ms
                DispatchQueue.main.async { self?.collectionView.reloadData() }
            case .failure(let err): print(err)
            }
        }
    }

    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        fetchPopular()
    }
}

