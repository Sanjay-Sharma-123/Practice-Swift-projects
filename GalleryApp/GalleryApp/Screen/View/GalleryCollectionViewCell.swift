//
//  GalleryCollectionViewCell.swift
//  GalleryApp
//
//  Created by Zencolor on 26/03/24.
//

import UIKit
import Photos

class GalleryCollectionViewCell: UICollectionViewCell {
    
    //MARK: - Declarations of IBOutlates
    @IBOutlet var galleryImgaeView: UIImageView!
    
    
    //MARK: - Variable Declarations
    var image = [PHAsset]()

    override class func awakeFromNib() {
        super.awakeFromNib()
    }
}
