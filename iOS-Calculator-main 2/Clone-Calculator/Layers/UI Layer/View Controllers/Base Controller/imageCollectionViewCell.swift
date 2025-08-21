//
//  imageCollectionViewCell.swift
//  Clone-Calculator
//
//  Created by Zencolor on 20/05/24.
//

import UIKit
import AVFoundation
import AVKit

protocol PlayVideo{
    func playButtonTapped(url: URL)
    func navigationBarHideShow(state: Bool)
}
class imageCollectionViewCell: UICollectionViewCell {
    
    //MARK: - IBOutlet Declarations
    @IBOutlet var cellImageView: UIImageView!
    @IBOutlet var scrollView: UIScrollView!
    @IBOutlet var playButton: UIButton!
    
    
    //MARK: - Variable Declarations
    var imageUrl: Content? = nil
    var delegate: PlayVideo?
    var isNavigationBarHidden = false
    
    
    //MARK: - Life Cycle Methods
    override func awakeFromNib() {
        // Configure scrollView
        self.scrollView.delegate = self
        self.scrollView.minimumZoomScale = 1.0
        self.scrollView.maximumZoomScale = 4.0
        
        // Add tap gesture recognizer to collectionView
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTapGesture(_:)))
        cellImageView.addGestureRecognizer(tapGesture)
        
        // Add double tap gesture recognizer to image view
        let doubleTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTapGesture.numberOfTapsRequired = 2
        cellImageView.isUserInteractionEnabled = true
        cellImageView.addGestureRecognizer(doubleTapGesture)
        
        // Ensure single tap requires double tap to fail
        tapGesture.require(toFail: doubleTapGesture)
    }

    //MARK: - IBAction Methods
    @IBAction func tapPlayButton(_ sender: UIButton){
        if let url = imageUrl?.path{
            delegate?.playButtonTapped(url: url)

        }
    }
    // MARK: - User Defined Functions
    
    func showImageInCollectionViewCell(imageUrl: Content){
        switch imageUrl.type{
        case .image(.png):
            getImage(imgUrl: imageUrl.path)
            
        case .image(.jpeg):
            getImage(imgUrl: imageUrl.path)
            
        case .video(.mp4):
            getVideoThumbnail(videoUrl: imageUrl.path)
            
            default:
                break
        }
    }
    
    func getImage(imgUrl: URL){
        if let image = UIImage(contentsOfFile: imgUrl.path) {
            cellImageView.image = image
            // Hide the Play button
            self.playButton.isHidden = true
        }
        else{
            cellImageView.image = UIImage(systemName: "lock.doc")
            self.playButton.isHidden = true
        }
    }
    
    func getVideoThumbnail(videoUrl: URL){
        // Unhide the play button
        self.playButton.isHidden = false
        let asset = AVAsset(url: videoUrl)
        let assetImageGenerator = AVAssetImageGenerator(asset: asset)
        assetImageGenerator.appliesPreferredTrackTransform = true
        
        let time = CMTime(seconds: 1, preferredTimescale: 60)
        do {
            let cgImage = try assetImageGenerator.copyCGImage(at: time, actualTime: nil)
            let thumbnail = UIImage(cgImage: cgImage)
            cellImageView.image = thumbnail
        } catch {
            cellImageView.image = UIImage(systemName: "lock.doc")
            self.playButton.isHidden = true
            print("Error: Unable to generate thumbnail for video - \(error)")
        }
    }
    
    
    //MARK: - @objc Methods
    @objc func handleDoubleTap(_ recognizer: UITapGestureRecognizer) {
        isNavigationBarHidden = true
        delegate?.navigationBarHideShow(state: isNavigationBarHidden)
        let scale = scrollView.zoomScale == 1 ? scrollView.maximumZoomScale : scrollView.minimumZoomScale
        scrollView.setZoomScale(scale, animated: true)
    }
    
    @objc func handleTapGesture(_ sender: UITapGestureRecognizer) {
        // Hide/show navigation bar and change background color with animation
        isNavigationBarHidden.toggle()
        delegate?.navigationBarHideShow(state: isNavigationBarHidden)

    }
        
    func zoomRectForScale(scale: CGFloat, center: CGPoint) -> CGRect {
        var zoomRect = CGRect()
        let scrollViewSize = scrollView.bounds.size
        zoomRect.size.width = scrollViewSize.width / scale
        zoomRect.size.height = scrollViewSize.height / scale
        zoomRect.origin.x = center.x - (zoomRect.size.width / 2.0)
        zoomRect.origin.y = center.y - (zoomRect.size.height / 2.0)
        return zoomRect
    }
}
    
    // MARK: - UIScrollViewDelegate Methods
    extension imageCollectionViewCell: UIScrollViewDelegate{
        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            return cellImageView
        }
    }
