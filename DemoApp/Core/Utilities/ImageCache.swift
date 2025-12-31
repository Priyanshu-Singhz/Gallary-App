import UIKit
import Combine

class ImageCache {
    static let shared = ImageCache()
    
    private let cache = NSCache<NSString, UIImage>()
    private let networkManager: NetworkManagerProtocol
    
    private init(networkManager: NetworkManagerProtocol = NetworkManager.shared) {
        self.networkManager = networkManager
        
        // Configure cache
        cache.countLimit = 100
        cache.totalCostLimit = 50 * 1024 * 1024 // 50MB
    }
    
    func loadImage(for imageModel: ImageModel) -> AnyPublisher<UIImage?, Never> {
        let cacheKey = NSString(string: imageModel.id)
        
        // Check memory cache first
        if let cachedImage = cache.object(forKey: cacheKey) {
            return Just(cachedImage).eraseToAnyPublisher()
        }
        
        // Download from network
        return networkManager.downloadImage(from: imageModel.thumbnailURL ?? imageModel.imageURL)
            .map { data -> UIImage? in
                guard let image = UIImage(data: data) else { return nil }
                
                // Cache in memory
                self.cache.setObject(image, forKey: cacheKey)
                
                return image
            }
            .catch { _ in Just(nil) }
            .eraseToAnyPublisher()
    }
    
    func clearCache() {
        cache.removeAllObjects()
    }
}