//
//  ViewController.swift
//  CheckTransition
//
//  Created by Zencolor on 08/04/24.
//

import UIKit

class ViewController: UIViewController, UIViewControllerTransitioningDelegate {
    
    @IBOutlet var button: UIButton!
    @IBOutlet var collectionView: UICollectionView!
    var reuseIdentifier = "ImageCell"
    
    let customTransitionAnimator = CustomTransitionAnimator()
    let customDismissAnimator = CustomDismissAnimator()
    var images: [UIImage] = [
        UIImage(named: "download (1)")!,
        UIImage(named: "download (2)")!,
        UIImage(named: "download (3)")!,
        UIImage(named: "download (4)")!,
        UIImage(named: "download (5)")!
    ]
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.transitioningDelegate = self
        self.collectionView.dataSource = self
        self.collectionView.register(UINib(nibName: "CollectionViewCell", bundle: nil), forCellWithReuseIdentifier: reuseIdentifier)
    }

    @IBAction func goToNextVC(_ sender: UIButton){
        guard let nextVC  = storyboard?.instantiateViewController(withIdentifier: "nextVC") as? NextViewController else{
            return
        }
        nextVC.transitioningDelegate = self
        nextVC.modalPresentationStyle = .fullScreen
        present(nextVC, animated: true, completion: nil)
    }
    
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return customTransitionAnimator
    }

    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return customDismissAnimator 
    }
}


extension ViewController: UICollectionViewDataSource{
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.images.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: reuseIdentifier, for: indexPath) as? CollectionViewCell else{
            fatalError("Gallery collection view cell is not found")
        }
        //        cell.backgroundColor = .red
        cell.imageview.image = self.images[indexPath.row]
        
        return cell
    }
    
}


//MARK: - UICollectoinViewDelegateFlowLayout Methods
extension ViewController: UICollectionViewDelegateFlowLayout{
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

