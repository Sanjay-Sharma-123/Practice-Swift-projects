//
//  imageViewController.swift
//  Clone-Calculator
//
//  Created by Zencolor on 20/05/24.
//

import UIKit

class imageViewController: UIViewController {

    //MARK: - IBOutlet Declarations
    @IBOutlet var imageView: UIImageView!
    
    
    //MARK: - Variable Declarations
    var imageUrl: URL?
    
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = title
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(title: "< Gallery", style: .plain, target: self, action: #selector(backToGallery))
       

        if let image = UIImage(contentsOfFile: imageUrl!.path) {
            imageView.image = image
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if self.navigationController != nil{
            self.navigationController?.navigationBar.titleTextAttributes  = [.foregroundColor: UIColor.black]
        }
    }
    
    //MARK: - User Defined Functions
    @objc func backToGallery() {
        dismiss(animated: true, completion: nil)
    }
}
