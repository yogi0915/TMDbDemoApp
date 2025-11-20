//
//  Constants.swift
//  TMDbDemoApp
//
//  Created by 3Embed on 20/11/25.
//

import Foundation

enum API {
    static var apiKey: String = "21d9867531cff77a7b17ff3e477ad5ca" // <-- Replace with your key
    static let base = "https://api.themoviedb.org/3"
    static let imageBase = "https://image.tmdb.org/t/p/w500"
}

struct Endpoints {
    static func popular(page: Int = 1) -> URL {
        return URL(string: "\(API.base)/movie/popular?api_key=\(API.apiKey)&page=\(page)")!
    }
    static func movieDetails(id: Int) -> URL {
        return URL(string: "\(API.base)/movie/\(id)?api_key=\(API.apiKey)&append_to_response=credits")!
    }
    static func movieVideos(id: Int) -> URL {
        return URL(string: "\(API.base)/movie/\(id)/videos?api_key=\(API.apiKey)")!
    }
    static func search(query: String) -> URL {
        let q = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "\(API.base)/search/movie?api_key=\(API.apiKey)&query=\(q)")!
    }
}
