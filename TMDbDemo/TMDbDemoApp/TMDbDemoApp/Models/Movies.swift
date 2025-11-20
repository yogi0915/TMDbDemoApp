//
//  Movies.swift
//  TMDbDemoApp
//
//  Created by 3Embed on 20/11/25.
//

import Foundation

struct MovieResponse: Codable {
    let page: Int
    let results: [Movie]
}

struct Movie: Codable, Hashable {
    let id: Int
    let title: String
    let overview: String?
    let posterPath: String?
    let voteAverage: Double
    let releaseDate: String?

    enum CodingKeys: String, CodingKey {
        case id, title, overview
        case posterPath = "poster_path"
        case voteAverage = "vote_average"
        case releaseDate = "release_date"
    }

    var posterURL: URL? {
        guard let path = posterPath else { return nil }
        return URL(string: API.imageBase + path)
    }
}
