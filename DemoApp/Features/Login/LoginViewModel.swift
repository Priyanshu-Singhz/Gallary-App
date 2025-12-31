//
//  LoginViewModel.swift
//  DemoApp
//
//  Created by Pryanshu Singh on 30/12/25.
//

import Foundation
import Combine

class LoginViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isLoggedIn = false
    
    private let authManager: AuthManagerProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(authManager: AuthManagerProtocol = AuthManager.shared) {
        self.authManager = authManager
        
        // Observe login state
        authManager.isLoggedIn
            .receive(on: DispatchQueue.main)
            .assign(to: \.isLoggedIn, on: self)
            .store(in: &cancellables)
    }
    
    func signInWithGoogle() {
        isLoading = true
        errorMessage = nil
        
        authManager.signInWithGoogle()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] user in
                    self?.isLoading = false
                }
            )
            .store(in: &cancellables)
    }
}

