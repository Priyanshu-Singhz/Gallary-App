//
//  ProfileViewController.swift
//  DemoApp
//
//  Created by Pryanshu Singh on 30/12/25.
//

import UIKit
import Combine

class ProfileViewController: UIViewController {
    
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var logoutButton: UIButton!
    
    private var viewModel = ProfileViewModel()
    private var cancellables = Set<AnyCancellable>()

    override func viewDidLoad() {
        super.viewDidLoad()
        profileImageView.layer.cornerRadius = 8
        bindViewModel()
    }
    
    
    private func bindViewModel() {
        // Bind user data
        viewModel.$user
            .receive(on: DispatchQueue.main)
            .sink { [weak self] user in
                self?.updateUI(with: user)
            }
            .store(in: &cancellables)
        
        // Bind loading state
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                self?.logoutButton.isEnabled = !isLoading
                self?.logoutButton.setTitle(isLoading ? "Signing Out..." : "Sign Out", for: .normal)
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
        
        // Bind navigation to login
        viewModel.$shouldNavigateToLogin
            .filter { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.navigateToLogin()
            }
            .store(in: &cancellables)
    }
    
    private func updateUI(with user: UserModel?) {
        guard let user = user else {
            // No user data available
            nameLabel.text = "Unknown User"
            emailLabel.text = "No email"
            profileImageView.image = UIImage(systemName: "person.circle.fill")
            return
        }
        
        nameLabel.text = user.name
        emailLabel.text = user.email
        
        // Load profile image if available
        if let profileImageURL = user.profileImageURL {
            loadProfileImage(from: profileImageURL)
        } else {
            profileImageView.image = UIImage(systemName: "person.circle.fill")
        }
    }
    
    private func loadProfileImage(from urlString: String) {
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data = data, let image = UIImage(data: data) else { return }
            
            DispatchQueue.main.async {
                self?.profileImageView.image = image
            }
        }.resume()
    }
        
    @IBAction func logoutButtonTapped(_ sender: UIButton) {
        let alert = UIAlertController(title: "Sign Out", message: "Are you sure you want to sign out?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Sign Out", style: .destructive) { [weak self] _ in
            self?.viewModel.signOut()
        })
        
        present(alert, animated: true)
    }
    
    private func navigateToLogin() {
        dismiss(animated: true) {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                let storyboard = UIStoryboard(name: Constants.Storyboards.auth, bundle: nil)
                if let loginVC = storyboard.instantiateViewController(withIdentifier: "Authscreen") as? LoginViewController {
                    window.rootViewController = loginVC
                    window.makeKeyAndVisible()
                }
            }
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
