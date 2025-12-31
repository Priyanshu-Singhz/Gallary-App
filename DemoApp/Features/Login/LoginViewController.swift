//
//  LoginViewController.swift
//  DemoApp
//
//  Created by Pryanshu Singh on 30/12/25.
//

import UIKit
import Combine

class LoginViewController: UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var googleSignInButton: UIButton!
    @IBOutlet weak var loadingIndicator: UIActivityIndicatorView!
    
    private var viewModel = LoginViewModel()
    private var cancellables = Set<AnyCancellable>()

    override func viewDidLoad() {
        super.viewDidLoad()
        self.loadingIndicator.isHidden = true
        bindViewModel()
    }
    
    private func bindViewModel() {
        // Bind loading state
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if isLoading {
                    self?.loadingIndicator?.startAnimating()
                    self?.googleSignInButton.isEnabled = false
                    self?.loadingIndicator.isHidden = false

                } else {
                    self?.loadingIndicator?.stopAnimating()
                    self?.loadingIndicator.isHidden = true
                    self?.googleSignInButton.isEnabled = true
                }
            }
            .store(in: &cancellables)
        
        // Bind error messages
        viewModel.$errorMessage
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] errorMessage in
                self?.showAlert(title: "Error", message: errorMessage)
            }
            .store(in: &cancellables)
        
        // Bind login success
        viewModel.$isLoggedIn
            .filter { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.navigateToGallery()
            }
            .store(in: &cancellables)
    }
    
    @IBAction @objc func googleSignInButtonTapped(_ sender: UIButton) {
        viewModel.signInWithGoogle()
    }
    
    private func navigateToGallery() {
        let storyboard = UIStoryboard(name: Constants.Storyboards.gallery, bundle: nil)
        if let galleryNavController = storyboard.instantiateInitialViewController() {
            galleryNavController.modalPresentationStyle = .fullScreen
            present(galleryNavController, animated: true)
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
