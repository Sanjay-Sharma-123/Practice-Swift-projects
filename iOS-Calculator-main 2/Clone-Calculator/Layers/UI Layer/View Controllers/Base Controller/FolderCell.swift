//
//  FolderCell.swift
//  Clone-Calculator
//
//  Created by Zencolor on 23/04/24.
//

import UIKit
import AVFoundation


class FolderCell: UICollectionViewCell {
    //MARK: - IBOutlet Declarations
    @IBOutlet var fileNameLabel: UILabel!
    @IBOutlet var fileDetailsLabel: UILabel!
    @IBOutlet var fileImageView: UIImageView!
    @IBOutlet var playButtonView: UIImageView!
    @IBOutlet var selectionView: UIImageView!
    
    
    //MARK: - Variable Declarations
    var state: Appstate = .none
    
    
    //MARK: - LifeCycle Methods
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    override var isSelected: Bool{
        didSet {
            if state == .selected {
                if isSelected {
                    selectionView.image = UIImage(systemName: "checkmark.circle")
                } else {
                    selectionView.image = UIImage(systemName: "circle")
                }
            }
        }
    }
    
//    func updateState(state: Appstate) {
//        self.state = state
//        
//    }
    
    
    
    //MARK: - User Defined Functions
    func configure(fileDetails: Content) {
        let fileType = fileDetails.type
        self.playButtonView.isHidden = true
        
        if state == .selected{
            selectionView.isHidden = false
        }
        else{
            selectionView.isHidden = true
        }
        
        switch fileType{
        case .folder:
            folderImage(folderName: fileDetails.name, fileCount: fileDetails.sizeOrCount, path: fileDetails.path, isFolderProtected: fileDetails.isProtected)
            
        case .image(.jpeg):
            galleryImage(path: fileDetails.path, folderName: fileDetails.name, size: fileDetails.sizeOrCount)
            
        case .image(.png):
            galleryImage(path: fileDetails.path, folderName: fileDetails.name, size: fileDetails.sizeOrCount)
            
        case .video(.mp4):
            videoThumbnail(path: fileDetails.path, folderName: fileDetails.name, size: fileDetails.sizeOrCount)
        
        case .enci:
            zipImage(folderName: fileDetails.name, path: fileDetails.path, size: fileDetails.sizeOrCount, isProtected: fileDetails.isProtected)
          
        default:
            break
        }
    }
    
    
    func folderImage(folderName: String, fileCount: String, path: URL, isFolderProtected: Bool){
        if isFolderProtected{
            if let image = UIImage(named: "Secure_Folder_Icon"){
            
                fileImageView.image = image
                fileNameLabel.text = folderName
                let itemString = Int(fileCount) == 1 ? " item" : " items"
                fileDetailsLabel.text = String(fileCount) + itemString
            }
        }
        else{
            // Load the image named "folder.fill"
            if let image = UIImage(named: "Folder_Icon") {
                // Set the color of the image to Dodger Blue
//                let dodgerBlueColor = UIColor(red: 30.0/255.0, green: 144.0/255.0, blue: 255.0/255.0, alpha: 1.0)
                fileImageView.image = image//.withTintColor(dodgerBlueColor, renderingMode: .alwaysOriginal)
                fileNameLabel.text = folderName
                let itemString = Int(fileCount) == 1 ? " item" : " items"
                fileDetailsLabel.text = fileCount + itemString
            }
        }
    }
    
    
    func zipImage(folderName: String, path: URL, size: String, isProtected: Bool){
        if isProtected{
            fileImageView.image = UIImage(systemName: "lock.doc")?.withTintColor(UIColor.gray, renderingMode: .alwaysOriginal)
        }
        else{
            fileImageView.image = UIImage(systemName: "doc")?.withTintColor(UIColor.gray, renderingMode: .alwaysOriginal)
        }
        fileNameLabel.text = path.deletingPathExtension().lastPathComponent
        fileDetailsLabel.text = size
    }
    
    
    func galleryImage(path: URL, folderName: String, size: String){
        if let image = UIImage(contentsOfFile: path.path) {
            fileImageView.image = image
            fileNameLabel.text = folderName
            fileDetailsLabel.text = size
        }
        else{
            fileImageView.image = UIImage(systemName: "lock.doc")?.withTintColor(UIColor.gray, renderingMode: .alwaysOriginal)
            fileNameLabel.text = path.deletingPathExtension().lastPathComponent
            fileDetailsLabel.text = size
        }
    }
    
    func videoThumbnail(path: URL, folderName: String, size: String){
        let asset = AVAsset(url: path)
        
            self.playButtonView.isHidden = false
            let assetImageGenerator = AVAssetImageGenerator(asset: asset)
            assetImageGenerator.appliesPreferredTrackTransform = true
            
            let time = CMTime(seconds: 1, preferredTimescale: 60)
            
            do {
                let cgImage = try assetImageGenerator.copyCGImage(at: time, actualTime: nil)
                let thumbnail = UIImage(cgImage: cgImage)
                fileImageView.image = thumbnail
                fileNameLabel.text = folderName
                
                fileDetailsLabel.text = size
            } catch {
                self.playButtonView.isHidden = true
                fileImageView.image = UIImage(systemName: "lock.doc")?.withTintColor(UIColor.gray, renderingMode: .alwaysOriginal)
                fileNameLabel.text = path.deletingPathExtension().lastPathComponent
                fileDetailsLabel.text = size
                print("Error: Unable to generate thumbnail for video - \(error)")
            }
        
    }
}
 
