//
//  PopOverViewController.swift
//  PhoneApp
//
//  Created by Zencolor on 05/03/24.
//

import UIKit

class PopOverViewController: UIViewController {
    
    // MARK: - PopoverViewController IBOutlets Declarations
    @IBOutlet var addNewContactButton: UIButton!
    @IBOutlet var addToExistingContactButton: UIButton!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    
    // MARK: - User Action Methods
    @IBAction func addNewContactTapped(_ sender: UIButton) {
        dismiss(animated: true, completion: nil)
    }

    @IBAction func addToExistingContactTapped(_ sender: UIButton) {
        dismiss(animated: true, completion: nil)
    }
    
    
}
