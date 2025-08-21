//
//  GalleryCollectoinVCCollectionViewController.swift
//  GalleryApp
//
//  Created by Zencolor on 26/03/24.
//

import UIKit
import Photos


class GalleryCollectionViewController: UICollectionViewController {

    //MARK: - Variabl Declarations
    private var images = [PHAsset]()
    private let reuseIdentifier = "gImageViewIdentifier"
    let customTransitionAnimator = CustomTransitionAnimator()

    let customTransition = CustomTransitionAnimator()
    let CustomDismiss = CustomDismissTransitionAnimator()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Register cell class
        self.collectionView.register(UINib(nibName: "GalleryCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: reuseIdentifier)
        populatePhotos()
    }
   

}


//MARK: - User Action Methods
extension GalleryCollectionViewController {
    private func populatePhotos(){
        PHPhotoLibrary.requestAuthorization{[weak self] status in
            if status == .authorized{
                let assets = PHAsset.fetchAssets(with: PHAssetMediaType.image, options: nil)
                
                assets.enumerateObjects{ (object, _, _) in
                    self?.images.append(object)
                }
//                self?.images.reverse()
                
                
                DispatchQueue.main.async{
                    self?.collectionView.reloadData()
                }
            }
        }
    }
}


//MARK: - User Action Methods
extension GalleryCollectionViewController{
    func showImage(_ image: UIImage) {
       
        
        
    }
}

// MARK: - UICollectionViewDataSource
extension GalleryCollectionViewController{
    override func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    
    override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.images.count
    }
    
    override func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: reuseIdentifier, for: indexPath) as? GalleryCollectionViewCell else{
            fatalError("Gallery collection view cell is not found")
        }
//        cell.backgroundColor = .red
        
        let asset = self.images[indexPath.row]
        
        let manager = PHImageManager.default()
        manager.requestImage(for: asset, targetSize: CGSize(width: 150, height: 150), contentMode: .aspectFit, options: nil) { image, _ in
            DispatchQueue.main.async{
                if let unwrappedImage = image{
                    cell.galleryImgaeView?.image = unwrappedImage
                }
                
            }
        }
        
        return cell
    }

}


// MARK: - UICollectionViewDelegate Methods
extension GalleryCollectionViewController {
    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let showImageVC = storyboard?.instantiateViewController(withIdentifier: "ShowGalleryImageCollectionVC") as? ShowGalleryImageCollectionVC else {
            return
        }
        
        showImageVC.selectedImageIndex = indexPath.row
        showImageVC.images = images
        
        // Use CustomNavigationController instead of UINavigationController
        let navigationController = CustomNavigationController(rootViewController: showImageVC)
        navigationController.transitioningDelegate = self
        navigationController.modalPresentationStyle = .fullScreen
        
        present(navigationController, animated: true, completion: nil)
    }

}

//MARK: - UICollectoinViewDelegateFlowLayout Methods
extension GalleryCollectionViewController: UICollectionViewDelegateFlowLayout{
    // How many images / item in a cell
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // Get collectoin view width
        let collectionWidth  = collectionView.bounds.width
        // How many images in a cell
        return CGSize(width: collectionWidth / 3 - 6, height: collectionWidth / 3 - 6)
    }
    
    // How many space between images in a cell
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 2
    }
    
    // How many space in a section
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 6
    }
    
    // Set the margins of the section
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 5, left: 2, bottom: 0, right: 2)
    }
}


// MARK: - UIViewControllerTransitioningDelegate
extension GalleryCollectionViewController: UIViewControllerTransitioningDelegate{
    
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return customTransition
    }
    
    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return CustomDismiss
    }
}
