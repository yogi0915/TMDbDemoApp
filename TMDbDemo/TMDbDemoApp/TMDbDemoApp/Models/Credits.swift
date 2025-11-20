//
//  Credits.swift
//  TMDbDemoApp
//
//  Created by 3Embed on 20/11/25.
//

import Foundation

struct CreditsResponse: Codable {
    let cast: [Cast]
}

struct Cast: Codable {
    let id: Int
    let name: String
    let character: String?
    let profilePath: String?

    enum CodingKeys: String, CodingKey {
        case id, name, character
        case profilePath = "profile_path"
    }
}
