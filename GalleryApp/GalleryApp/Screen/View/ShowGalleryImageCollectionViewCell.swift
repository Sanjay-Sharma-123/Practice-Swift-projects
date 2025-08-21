//
//  ShowGalleryImageCollectionViewCell.swift
//  GalleryApp
//
//  Created by Zencolor on 28/03/24.
//

import UIKit

class ShowGalleryImageCollectionViewCell: UICollectionViewCell{
    
    @IBOutlet var showGalleryImgaeView: UIImageView!
    var doubleTapGesture: UITapGestureRecognizer!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        // Add double tap gesture recognizer to image view
        doubleTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTapGesture.numberOfTapsRequired = 2
        showGalleryImgaeView.isUserInteractionEnabled = true
        showGalleryImgaeView.addGestureRecognizer(doubleTapGesture)
    }
    
    @objc func handleDoubleTap(_ recognizer: UITapGestureRecognizer) {
        if recognizer.state == .ended {
            guard let collectionView = superview as? UICollectionView,
                  let indexPath = collectionView.indexPath(for: self),
                  let viewController = collectionView.delegate as? ShowGalleryImageCollectionVC else {
                return
            }
            
            let fullScreenImageViewController = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "FullScreenImageViewController") as! FullScreenImageViewController
            fullScreenImageViewController.asset = viewController.images[indexPath.item]
            fullScreenImageViewController.delegate = viewController // Set the delegate here
            
            fullScreenImageViewController.modalPresentationStyle = .fullScreen
            viewController.present(fullScreenImageViewController, animated: true, completion: nil)
        }
    }

}
