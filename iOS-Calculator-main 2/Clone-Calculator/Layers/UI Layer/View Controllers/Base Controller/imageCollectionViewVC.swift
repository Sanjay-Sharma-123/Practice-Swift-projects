//
//  imageCollectionViewVC.swift
//  Clone-Calculator
//
//  Created by Zencolor on 20/05/24.
//

import UIKit
import AVKit


class imageCollectionViewVC: UIViewController {
    //MARK: - IBOutlet Declarations
    @IBOutlet var collectionView: UICollectionView!
    
    //MARK: - Variable Declarations
    let CELL_IDENTIFIER = "imageCell"
    var imagesUrlList: [Content] = []
    var selectedImageIndexPath: IndexPath?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(title: "< Gallery", style: .plain, target: self, action: #selector(backToGallery))
        

        self.collectionView.dataSource = self
        self.collectionView.delegate = self
        
        
        //Register the cell
        self.collectionView.register(UINib(nibName: "imageCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: CELL_IDENTIFIER)
        self.collectionView.isHidden = true
        
        //CollectionView background color
        collectionView.backgroundColor = UIColor(named: "White")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if self.navigationController != nil{
            self.navigationController?.navigationBar.titleTextAttributes  = [.foregroundColor: UIColor.black]
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.collectionView.scrollToItem(at: selectedImageIndexPath!, at: .centeredHorizontally, animated: false)
        self.collectionView.isHidden = false
    }
    
    //MARK: - User Defined Functions
    @objc func backToGallery() {
        dismiss(animated: true, completion: nil)
    }
    
   
    func playVideo(url: URL) {
        let player = AVPlayer(url: url)
        let playerViewController = AVPlayerViewController()
        playerViewController.player = player
        present(playerViewController, animated: true) {
            playerViewController.player!.play()
        }
    }
}

//MARK: - UICollectionView Data Source Methods
extension imageCollectionViewVC: UICollectionViewDataSource{
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        imagesUrlList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CELL_IDENTIFIER, for: indexPath) as? imageCollectionViewCell else {
            fatalError("Unable to dequeue FolderCell")
        }
        let imageUrl = imagesUrlList[indexPath.row]
        cell.delegate = self
        cell.imageUrl = imageUrl
        cell.showImageInCollectionViewCell(imageUrl: imageUrl)
        self.navigationItem.title = imageUrl.name
        return cell
    }
}


//MARK: - UICollectoinViewDelegateFlowLayout Methods
extension imageCollectionViewVC: UICollectionViewDelegateFlowLayout{
    // How many images / item in a cell
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // Get collectoin view width
        let cellWidth  = collectionView.bounds.width
        let cellHeight = collectionView.bounds.height

        // How many images in a cell
        return CGSize(width: cellWidth, height: cellHeight
        )
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }

    
    // Set the margins of the section
        func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
            return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        }
}


//MARK: - User Defined Delegate Methods
extension imageCollectionViewVC: PlayVideo{
    func navigationBarHideShow(state: Bool) {
        self.navigationController?.navigationBar.isHidden = state
        self.view.backgroundColor = state ? .black : .white
    }
    
    func playButtonTapped(url: URL) {
        playVideo(url: url)
    }
    
    
}
