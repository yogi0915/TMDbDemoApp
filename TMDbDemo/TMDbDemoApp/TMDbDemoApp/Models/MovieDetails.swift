//
//  MovieDetails.swift
//  TMDbDemoApp
//
//  Created by 3Embed on 20/11/25.
//

import Foundation

struct MovieDetail: Codable {
    let id: Int
    let title: String
    let overview: String?
    let runtime: Int?
    let genres: [Genre]
    let voteAverage: Double
    let posterPath: String?
    let credits: CreditsResponse?

    enum CodingKeys: String, CodingKey {
        case id, title, overview, runtime, genres
        case voteAverage = "vote_average"
        case posterPath = "poster_path"
        case credits
    }

    var posterURL: URL? { posterPath.flatMap { URL(string: API.imageBase + $0) } }
}

struct Genre: Codable {
    let id: Int
    let name: String
}
