//
//  favouriteStores.swift
//  TMDbDemoApp
//
//  Created by 3Embed on 20/11/25.
//

import Foundation

class FavoritesStore {
    static let shared = FavoritesStore()
    private init() {}

    private let key = "favorites"

    var favorites: Set<Int> {
        get { Set(UserDefaults.standard.array(forKey: key) as? [Int] ?? []) }
        set { UserDefaults.standard.set(Array(newValue), forKey: key) }
    }
}
