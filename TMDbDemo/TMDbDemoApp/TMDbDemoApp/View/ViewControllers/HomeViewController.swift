//
//  HomeViewController.swift
//  TMDbDemoApp
//
//  Created by 3Embed on 20/11/25.
//

import UIKit

class HomeViewController: UIViewController {

    private let viewModel = HomeViewModel()
    private var collectionView: UICollectionView!
    private let searchController = UISearchController(searchResultsController: nil)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Popular"
        view.backgroundColor = .systemBackground

        setupCollectionView()
        setupSearch()
        bindViewModel()

        viewModel.loadPopular()
    }

    private func bindViewModel() {
        viewModel.onReload = { [weak self] in
            self?.collectionView.reloadData()
        }

        viewModel.onError = { message in
            print("Error:", message)
        }
    }

    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.sectionInset = UIEdgeInsets(top: 10, left: 15, bottom: 10, right: 15)
        layout.minimumInteritemSpacing = 12
        layout.minimumLineSpacing = 16

        let width = (view.bounds.width - 15 - 15 - 12) / 2
        layout.itemSize = CGSize(width: width, height: width * 1.8)

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .systemBackground
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.register(MovieCell.self, forCellWithReuseIdentifier: MovieCell.reuseId)
        collectionView.dataSource = self
        collectionView.delegate = self

        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupSearch() {
        navigationItem.searchController = searchController
        searchController.searchBar.delegate = self
        searchController.obscuresBackgroundDuringPresentation = false
        definesPresentationContext = true
    }
}

extension HomeViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.movies.count
    }

    func collectionView(_ cv: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let m = viewModel.movies[indexPath.item]

        let cell = cv.dequeueReusableCell(withReuseIdentifier: MovieCell.reuseId, for: indexPath) as! MovieCell
        cell.configure(with: m, favorited: viewModel.favorites.contains(m.id))

        cell.onFavTapped = { [weak self] in
            self?.viewModel.toggleFavorite(m.id)
            cv.reloadItems(at: [indexPath])
        }

        return cell
    }

    func collectionView(_ cv: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let m = viewModel.movies[indexPath.item]
        navigationController?.pushViewController(
            DetailViewController(movieId: m.id),
            animated: true
        )
    }
}

extension HomeViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        guard let q = searchBar.text, !q.isEmpty else { return }
        viewModel.search(q)
    }

    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        viewModel.loadPopular()
    }
}
