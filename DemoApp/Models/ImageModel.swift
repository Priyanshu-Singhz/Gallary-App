//
//  ImageModel.swift
//  DemoApp
//
//  Created by Pryanshu Singh on 30/12/25.
//

import Foundation

struct ImageModel: Codable, Identifiable {
    let id: String
    let imageURL: String
    let thumbnailURL: String?
    let description: String?
    let altDescription: String?
    let width: Int
    let height: Int
    let createdAt: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case imageURL = "urls"
        case description
        case altDescription = "alt_description"
        case width
        case height
        case createdAt = "created_at"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        altDescription = try container.decodeIfPresent(String.self, forKey: .altDescription)
        width = try container.decode(Int.self, forKey: .width)
        height = try container.decode(Int.self, forKey: .height)
        createdAt = try container.decodeIfPresent(String.self, forKey: .createdAt)
        
        // Parse nested URLs object
        let urls = try container.nestedContainer(keyedBy: URLKeys.self, forKey: .imageURL)
        imageURL = try urls.decode(String.self, forKey: .regular)
        thumbnailURL = try urls.decodeIfPresent(String.self, forKey: .thumb)
    }
    
    private enum URLKeys: String, CodingKey {
        case regular, thumb
    }
    
    // Custom initializer for local data
    init(id: String, imageURL: String, thumbnailURL: String? = nil, description: String? = nil, altDescription: String? = nil, width: Int = 0, height: Int = 0, createdAt: String? = nil) {
        self.id = id
        self.imageURL = imageURL
        self.thumbnailURL = thumbnailURL
        self.description = description
        self.altDescription = altDescription
        self.width = width
        self.height = height
        self.createdAt = createdAt
    }
}

struct UnsplashResponse: Codable {
    let results: [ImageModel]
    let total: Int
    let totalPages: Int
    
    enum CodingKeys: String, CodingKey {
        case results
        case total
        case totalPages = "total_pages"
    }
}
