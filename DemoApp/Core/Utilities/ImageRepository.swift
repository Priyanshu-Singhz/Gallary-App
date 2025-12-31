import Foundation
import Combine
import Network

protocol ImageRepositoryProtocol {
    func fetchImages(query: String, page: Int, perPage: Int) -> AnyPublisher<[ImageModel], Error>
    func isNetworkAvailable() -> Bool
}

class ImageRepository: ImageRepositoryProtocol {
    private let networkManager: NetworkManagerProtocol
    private let coreDataManager: CoreDataManagerProtocol
    
    init(networkManager: NetworkManagerProtocol = NetworkManager.shared,
         coreDataManager: CoreDataManagerProtocol = CoreDataManager.shared) {
        self.networkManager = networkManager
        self.coreDataManager = coreDataManager
    }
    
    func isNetworkAvailable() -> Bool {
        let monitor = NWPathMonitor()
        var isConnected = false
        monitor.pathUpdateHandler = { path in isConnected = path.status == .satisfied }
        monitor.start(queue: DispatchQueue(label: "NetworkCheck"))
        Thread.sleep(forTimeInterval: 0.1)
        monitor.cancel()
        return isConnected
    }
    
    func fetchImages(query: String = Constants.API.defaultQuery, page: Int, perPage: Int = Constants.API.perPage) -> AnyPublisher<[ImageModel], Error> {
        // For testing purposes, return mock data if API key is not configured
        if Constants.API.unsplashAccessKey == "YOUR_UNSPLASH_ACCESS_KEY" {
            return Just(createMockImages())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
        
        if isNetworkAvailable() {
            return networkManager.request(.searchImages(query: query, page: page, perPage: perPage), responseType: UnsplashResponse.self)
                .map { response in
                    response.results.forEach { image in
                        _ = self.coreDataManager.saveImage(image, imageData: nil)
                            .sink(receiveCompletion: { _ in }, receiveValue: { _ in })
                    }
                    return response.results
                }
                .catch { _ in self.coreDataManager.fetchImages(page: page, limit: perPage) }
                .eraseToAnyPublisher()
        } else {
            return coreDataManager.fetchImages(page: page, limit: perPage)
        }
    }
    
    private func createMockImages() -> [ImageModel] {
        return [
            ImageModel(id: "1", imageURL: "https://images.unsplash.com/photo-1506905925346-21bda4d32df4", thumbnailURL: "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400", description: "Beautiful mountain landscape", altDescription: "Mountain view", width: 1920, height: 1080),
            ImageModel(id: "2", imageURL: "https://images.unsplash.com/photo-1441974231531-c6227db76b6e", thumbnailURL: "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=400", description: "Forest path", altDescription: "Forest trail", width: 1920, height: 1080),
            ImageModel(id: "3", imageURL: "https://images.unsplash.com/photo-1426604966848-d7adac402bff", thumbnailURL: "https://images.unsplash.com/photo-1426604966848-d7adac402bff?w=400", description: "Lake reflection", altDescription: "Lake view", width: 1920, height: 1080),
            ImageModel(id: "4", imageURL: "https://images.unsplash.com/photo-1501594907352-04cda38ebc29", thumbnailURL: "https://images.unsplash.com/photo-1501594907352-04cda38ebc29?w=400", description: "Sunset over water", altDescription: "Sunset", width: 1920, height: 1080),
            ImageModel(id: "5", imageURL: "https://images.unsplash.com/photo-1469474968028-56623f02e42e", thumbnailURL: "https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=400", description: "Mountain peak", altDescription: "Mountain", width: 1920, height: 1080)
        ]
    }
}