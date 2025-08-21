//
//  NextViewController.swift
//  CheckTransition
//
//  Created by Zencolor on 08/04/24.
//

import UIKit

class NextViewController: UIViewController {

    @IBOutlet var backButton: UIButton!
    @IBOutlet var collectionView: UICollectionView!
    var testingImage: UIImage?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
    }
    

    @IBAction func goBack(_ sender: UIButton){
        dismiss(animated: true, completion: nil)
    }

}
