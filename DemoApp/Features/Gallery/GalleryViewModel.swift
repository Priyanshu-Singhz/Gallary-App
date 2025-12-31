//
//  GalleryViewModel.swift
//  DemoApp
//
//  Created by Pryanshu Singh on 30/12/25.
//

import Foundation
import Combine

class GalleryViewModel: ObservableObject {
    @Published var images: [ImageModel] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isOffline = false
    
    private let imageRepository: ImageRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    private var currentPage = 1
    private let perPage = 20
    private var isLoadingMore = false
    
    init(imageRepository: ImageRepositoryProtocol = ImageRepository()) {
        self.imageRepository = imageRepository
        loadImages()
    }
    
    func loadImages() {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        currentPage = 1
        isOffline = !imageRepository.isNetworkAvailable()
        
        imageRepository.fetchImages(query: "nature", page: currentPage, perPage: perPage)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] newImages in
                    self?.isLoading = false
                    self?.images = newImages
                }
            )
            .store(in: &cancellables)
    }
    
    func loadMoreImages() {
        guard !isLoading && !isLoadingMore else { return }
        
        isLoadingMore = true
        currentPage += 1
        
        imageRepository.fetchImages(query: "nature", page: currentPage, perPage: perPage)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoadingMore = false
                    if case .failure = completion {
                        self?.currentPage -= 1 // Revert page increment on error
                    }
                },
                receiveValue: { [weak self] newImages in
                    self?.isLoadingMore = false
                    self?.images.append(contentsOf: newImages)
                }
            )
            .store(in: &cancellables)
    }
    
    func refreshImages() {
        images.removeAll()
        loadImages()
    }
}

