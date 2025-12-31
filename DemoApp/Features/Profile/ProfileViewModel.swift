//
//  ProfileViewModel.swift
//  DemoApp
//
//  Created by Pryanshu Singh on 30/12/25.
//

import Foundation
import Combine

class ProfileViewModel: ObservableObject {
    @Published var user: UserModel?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var shouldNavigateToLogin = false
    
    private let authManager: AuthManagerProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(authManager: AuthManagerProtocol = AuthManager.shared) {
        self.authManager = authManager
        
        // Observe current user
        authManager.currentUser
            .receive(on: DispatchQueue.main)
            .assign(to: \.user, on: self)
            .store(in: &cancellables)
    }
    
    func signOut() {
        isLoading = true
        errorMessage = nil
        
        authManager.signOut()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    } else {
                        // Successfully signed out, trigger navigation
                        self?.shouldNavigateToLogin = true
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.isLoading = false
                }
            )
            .store(in: &cancellables)
    }
}

