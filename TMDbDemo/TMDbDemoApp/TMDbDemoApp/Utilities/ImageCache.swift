//
//  ImageCache.swift
//  TMDbDemoApp
//
//  Created by 3Embed on 20/11/25.
//

import UIKit

class ImageCache {
    static let shared = ImageCache()
    private let cache = NSCache<NSURL, UIImage>()
    
    func image(url: URL, completion: @escaping (UIImage?) -> Void) {
        if let cached = cache.object(forKey: url as NSURL) { completion(cached); return }
        
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data, let img = UIImage(data: data) else {
                completion(nil); return
            }
            self.cache.setObject(img, forKey: url as NSURL)
            completion(img)
        }.resume()
    }
}
