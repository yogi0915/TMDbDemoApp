//
//  Untitled.swift
//  TMDbDemoApp
//
//  Created by 3Embed on 20/11/25.
//

import Foundation

final class TMDBClient {
    static let shared = TMDBClient()
    private let session = URLSession(configuration: .default)

    private init() {}

    func fetchPopular(completion: @escaping (Result<[Movie], Error>) -> Void) {
        let url = Endpoints.popular()
        session.dataTask(with: url) { data, resp, err in
            if let err = err { completion(.failure(err)); return }
            guard let data = data else { completion(.failure(NSError(domain: "no-data", code: 0))); return }
            do {
                let resp = try JSONDecoder().decode(MovieResponse.self, from: data)
                DispatchQueue.main.async{
                    completion(.success(resp.results))
                }
            } catch {
                DispatchQueue.main.async{
                    completion(.failure(error))
                }
            }
        }.resume()
    }

    func fetchMovieDetail(id: Int, completion: @escaping (Result<MovieDetail, Error>) -> Void) {
        let url = Endpoints.movieDetails(id: id)
        session.dataTask(with: url) { data, resp, err in
            if let err = err { completion(.failure(err)); return }
            guard let data = data else { completion(.failure(NSError(domain: "no-data", code: 0))); return }
            do {
                let detail = try JSONDecoder().decode(MovieDetail.self, from: data)
                DispatchQueue.main.async{
                    completion(.success(detail))
                }
            } catch {
                DispatchQueue.main.async{
                    completion(.failure(error))
                }
            }
        }.resume()
    }

    func fetchVideos(id: Int, completion: @escaping (Result<[Video], Error>) -> Void) {
        let url = Endpoints.movieVideos(id: id)
        session.dataTask(with: url) { data, resp, err in
            if let err = err { completion(.failure(err)); return }
            guard let data = data else { completion(.failure(NSError(domain: "no-data", code: 0))); return }
            do {
                let videos = try JSONDecoder().decode(VideoResponse.self, from: data)
                completion(.success(videos.results))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }

    func searchMovies(query: String, completion: @escaping (Result<[Movie], Error>) -> Void) {
        let url = Endpoints.search(query: query)
        session.dataTask(with: url) { data, resp, err in
            if let err = err { completion(.failure(err)); return }
            guard let data = data else { completion(.failure(NSError(domain: "no-data", code: 0))); return }
            do {
                let resp = try JSONDecoder().decode(MovieResponse.self, from: data)
                completion(.success(resp.results))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}
