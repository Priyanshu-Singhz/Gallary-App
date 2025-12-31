//
//  ImagePreviewViewController.swift
//  DemoApp
//
//  Created by Pryanshu Singh on 30/12/25.
//

import UIKit
import Combine

class ImagePreviewViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    
    var imageModel: ImageModel?
    private var cancellable: AnyCancellable?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadImage()
    }
    
    private func setupUI() {
        view.backgroundColor = .black
        
        // Add a close button to navigation
        let closeButton = UIBarButtonItem(
            image: UIImage(systemName: "xmark"),
            style: .plain,
            target: self,
            action: #selector(closeButtonTapped)
        )
        closeButton.tintColor = .white
        navigationItem.rightBarButtonItem = closeButton
        
        // Make navigation bar transparent
        navigationController?.navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationController?.navigationBar.shadowImage = UIImage()
        navigationController?.navigationBar.isTranslucent = true
    }
    
    private func loadImage() {
        guard let imageModel = imageModel else { return }
        
        cancellable = ImageCache.shared.loadImage(for: imageModel)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] image in
                self?.imageView.image = image ?? UIImage(systemName: "photo")
            }
    }
    
    @objc private func closeButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
}
