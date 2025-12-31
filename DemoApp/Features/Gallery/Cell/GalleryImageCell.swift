//
//  GalleryImageCell.swift
//  DemoApp
//
//  Created by Pryanshu Singh on 30/12/25.
//

import UIKit
import Combine

class GalleryImageCell: UICollectionViewCell {
    static let identifier = "ImageCell"
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var loader: UIActivityIndicatorView!
    
    private var cancellable: AnyCancellable?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        imageView.layer.cornerRadius = 8
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.image = nil
        cancellable?.cancel()
        loader.stopAnimating()
    }
    
    
    func configure(with imageModel: ImageModel) {
        loader.startAnimating()
        
        cancellable = ImageCache.shared.loadImage(for: imageModel)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] image in
                self?.loader.stopAnimating()
                self?.imageView.image = image ?? UIImage(systemName: "photo")
            }
    }
}
