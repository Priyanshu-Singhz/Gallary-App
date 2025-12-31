//
//  GalleryViewController.swift
//  DemoApp
//
//  Created by Pryanshu Singh on 30/12/25.
//

import UIKit
import Combine

class GalleryViewController: UIViewController {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    private var viewModel = GalleryViewModel()
    private var cancellables = Set<AnyCancellable>()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCollectionView()
        bindViewModel()
    }
    
    private func setupUI() {
        
        // Add profile button
        let profileButton = UIBarButtonItem(
            image: UIImage(systemName: "person.circle"),
            style: .plain,
            target: self,
            action: #selector(profileButtonTapped)
        )
        navigationItem.rightBarButtonItem = profileButton
        
        // Add refresh button
        let refreshButton = UIBarButtonItem(
            image: UIImage(systemName: "arrow.clockwise"),
            style: .plain,
            target: self,
            action: #selector(refreshButtonTapped)
        )
        navigationItem.leftBarButtonItem = refreshButton
    }
    
    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 10
        layout.minimumLineSpacing = 10
        layout.sectionInset = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
        
        let width = (view.frame.width - 30) / 2
        layout.itemSize = CGSize(width: width, height: width * 1.2)
        
        collectionView.collectionViewLayout = layout
        collectionView.delegate = self
        collectionView.dataSource = self
        
    }
    
    private func bindViewModel() {
        // Bind images
        viewModel.$images
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.collectionView.reloadData()
            }
            .store(in: &cancellables)
        
        // Bind loading state
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Loading state handled by individual cells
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
        
        // Bind offline status
        viewModel.$isOffline
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isOffline in
                if isOffline {
                    self?.showOfflineBanner()
                }
            }
            .store(in: &cancellables)
    }
    
    @objc private func profileButtonTapped() {
        let storyboard = UIStoryboard(name: Constants.Storyboards.profile, bundle: nil)
        if let profileNavController = storyboard.instantiateInitialViewController() {
            present(profileNavController, animated: true)
        }
    }
    
    @objc private func refreshButtonTapped() {
        viewModel.refreshImages()
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func showOfflineBanner() {
        let alert = UIAlertController(title: "Offline Mode", message: "You're viewing cached images. Connect to internet for latest content.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "GalleryToImagePreview",
           let imagePreviewVC = segue.destination as? ImagePreviewViewController,
           let imageModel = sender as? ImageModel {
            imagePreviewVC.imageModel = imageModel
        }
    }
}

// MARK: - UICollectionViewDataSource
extension GalleryViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.images.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: GalleryImageCell.identifier, for: indexPath) as! GalleryImageCell
        let image = viewModel.images[indexPath.item]
        cell.configure(with: image)
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension GalleryViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let image = viewModel.images[indexPath.item]
        // Use the segue that's already set up in the storyboard
        performSegue(withIdentifier: "GalleryToImagePreview", sender: image)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let height = scrollView.frame.size.height
        
        // Load more when user scrolls to bottom
        if offsetY > contentHeight - height - 100 {
            viewModel.loadMoreImages()
        }
    }
}
