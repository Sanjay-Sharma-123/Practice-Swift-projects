//
//  FullScreenImageViewController.swift
//  GalleryApp
//
//  Created by Zencolor on 03/04/24.
//

import UIKit
import Photos

class FullScreenImageViewController: UIViewController, UIScrollViewDelegate {
    
    @IBOutlet var scrollView: UIScrollView!
    @IBOutlet var imageView: UIImageView!
    
    var asset: PHAsset?
    var selectedIndex: Int?
    weak var delegate: FullScreenImageViewControllerDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        scrollView.delegate = self
        scrollView.minimumZoomScale = 1.0
        scrollView.maximumZoomScale = 1.5
        
        if let asset = asset {
            let manager = PHImageManager.default()
            let options = PHImageRequestOptions()
            options.isSynchronous = true
            manager.requestImage(for: asset, targetSize: CGSize(width: asset.pixelWidth, height: asset.pixelHeight), contentMode: .aspectFit, options: options) { (image, _) in
                DispatchQueue.main.async {
                    self.imageView.image = image
                }
            }
        }
        
        // Add double tap gesture recognizer to dismiss the view controller
        let doubleTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTapGesture.numberOfTapsRequired = 2
        view.isUserInteractionEnabled = true
        view.addGestureRecognizer(doubleTapGesture)
    }
    
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return imageView
    }
    
    @objc func handleDoubleTap(_ recognizer: UITapGestureRecognizer) {
        if recognizer.state == .ended {
            delegate?.fullScreenImageViewControllerDidDismiss(self, selectedIndex: selectedIndex)
            dismiss(animated: true, completion: nil)
        }
    }
}

protocol FullScreenImageViewControllerDelegate: AnyObject {
    func fullScreenImageViewControllerDidDismiss(_ controller: FullScreenImageViewController, selectedIndex: Int?)
}
