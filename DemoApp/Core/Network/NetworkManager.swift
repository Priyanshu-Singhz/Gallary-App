import Foundation
import Combine

protocol NetworkManagerProtocol {
    func request<T: Codable>(_ endpoint: APIEndpoint, responseType: T.Type) -> AnyPublisher<T, NetworkError>
    func downloadImage(from url: String) -> AnyPublisher<Data, NetworkError>
}

class NetworkManager: NetworkManagerProtocol {
    static let shared = NetworkManager()
    private let session = URLSession.shared
    
    private init() {}
    
    func request<T: Codable>(_ endpoint: APIEndpoint, responseType: T.Type) -> AnyPublisher<T, NetworkError> {
        guard let url = endpoint.url else { return Fail(error: NetworkError.invalidURL).eraseToAnyPublisher() }
        
        var request = URLRequest(url: url)
        request.setValue("Client-ID \(Constants.API.unsplashAccessKey)", forHTTPHeaderField: "Authorization")
        
        return session.dataTaskPublisher(for: request)
            .map(\.data)
            .decode(type: T.self, decoder: JSONDecoder())
            .mapError { _ in NetworkError.decodingError }
            .eraseToAnyPublisher()
    }
    
    func downloadImage(from url: String) -> AnyPublisher<Data, NetworkError> {
        guard let imageURL = URL(string: url) else {
            return Fail(error: NetworkError.invalidURL).eraseToAnyPublisher()
        }
        
        return session.dataTaskPublisher(for: imageURL)
            .map(\.data)
            .mapError { _ in NetworkError.networkError }
            .eraseToAnyPublisher()
    }
}

enum NetworkError: Error {
    case invalidURL, decodingError, networkError
}

enum APIEndpoint {
    case searchImages(query: String, page: Int, perPage: Int)
    
    var url: URL? {
        var components = URLComponents(string: Constants.API.baseURL + "/search/photos")
        switch self {
        case .searchImages(let query, let page, let perPage):
            components?.queryItems = [
                URLQueryItem(name: "query", value: query),
                URLQueryItem(name: "page", value: "\(page)"),
                URLQueryItem(name: "per_page", value: "\(perPage)")
            ]
        }
        return components?.url
    }
}