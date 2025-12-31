import Foundation
import CoreData
import Combine
import UIKit

protocol CoreDataManagerProtocol {
    func saveImage(_ image: ImageModel, imageData: Data?) -> AnyPublisher<Void, Error>
    func fetchImages(page: Int, limit: Int) -> AnyPublisher<[ImageModel], Error>
    func deleteAllImages() -> AnyPublisher<Void, Error>
    func getImageData(for id: String) -> Data?
}

class CoreDataManager: CoreDataManagerProtocol {
    static let shared = CoreDataManager()
    
    private var context: NSManagedObjectContext {
        return (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }
    
    private init() {}
    
    func saveImage(_ image: ImageModel, imageData: Data?) -> AnyPublisher<Void, Error> {
        return Future { [weak self] promise in
            self?.context.perform {
                let fetchRequest: NSFetchRequest<ImageEntity> = ImageEntity.fetchRequest()
                fetchRequest.predicate = NSPredicate(format: "id == %@", image.id)
                
                do {
                    let existingImages = try self?.context.fetch(fetchRequest) ?? []
                    let imageEntity = existingImages.first ?? ImageEntity(context: self!.context)
                    
                    imageEntity.id = image.id
                    imageEntity.imageURL = image.imageURL
                    imageEntity.imageData = imageData
                    
                    try self?.context.save()
                    promise(.success(()))
                } catch {
                    promise(.failure(error))
                }
            }
        }.eraseToAnyPublisher()
    }
    
    func fetchImages(page: Int, limit: Int) -> AnyPublisher<[ImageModel], Error> {
        return Future { [weak self] promise in
            self?.context.perform {
                let fetchRequest: NSFetchRequest<ImageEntity> = ImageEntity.fetchRequest()
                fetchRequest.fetchLimit = limit
                fetchRequest.fetchOffset = (page - 1) * limit
                
                do {
                    let imageEntities = try self?.context.fetch(fetchRequest) ?? []
                    let images = imageEntities.compactMap { entity -> ImageModel? in
                        guard let id = entity.id, let imageURL = entity.imageURL else { return nil }
                        return ImageModel(id: id, imageURL: imageURL, thumbnailURL: imageURL, 
                                        description: nil, altDescription: nil, width: 400, height: 600)
                    }
                    promise(.success(images))
                } catch {
                    promise(.failure(error))
                }
            }
        }.eraseToAnyPublisher()
    }
    
    func deleteAllImages() -> AnyPublisher<Void, Error> {
        return Future { [weak self] promise in
            self?.context.perform {
                let deleteRequest = NSBatchDeleteRequest(fetchRequest: ImageEntity.fetchRequest())
                do {
                    try self?.context.execute(deleteRequest)
                    try self?.context.save()
                    promise(.success(()))
                } catch {
                    promise(.failure(error))
                }
            }
        }.eraseToAnyPublisher()
    }
    
    func getImageData(for id: String) -> Data? {
        let fetchRequest: NSFetchRequest<ImageEntity> = ImageEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", id)
        fetchRequest.fetchLimit = 1
        
        return try? context.fetch(fetchRequest).first?.imageData
    }
}