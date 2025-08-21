//
//  popOverVc.swift
//  PhoneApp
//
//  Created by Zencolor on 18/03/24.
//

import UIKit

class popOverVc: UIViewController {

    // MARK: - PopoverViewController IBOutlets Declarations
    @IBOutlet var addNewContactButton: UIButton!
    @IBOutlet var addToExistingContactButton: UIButton!
    
    //MARK: - Variable Declaration
    var phoneNumber: String?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    
    // MARK: - User Action Methods
    
    @IBAction func addNewContactTapped(_ sender: UIButton) {
        guard let popOverAddNewContactVC = self.storyboard?.instantiateViewController(withIdentifier: "PopOverAddNewContactVC") as? AddNewContactViewController  else{
            return
        }
        let navigationController = UINavigationController(rootViewController: popOverAddNewContactVC)
        popOverAddNewContactVC.receivePhoneNumber = phoneNumber
        
        // Set the presentation style
        navigationController.modalPresentationStyle = .popover
        
        // Present the popover
        present(navigationController, animated: true, completion: nil)
    }
    
    @IBAction func addToExistingContactTapped(_ sender: UIButton) {
        dismiss(animated: true, completion: nil)
    }

}

