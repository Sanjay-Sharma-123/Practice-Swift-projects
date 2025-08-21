//
//  KeypadViewController.swift
//  PhoneApp
//
//  Created by Zencolor on 04/03/24.
//

import UIKit

class KeypadViewController: UIViewController {
    
    //MARK: - Decalration of IBOutlets
    @IBOutlet var phoneNumber: UITextField!
    @IBOutlet var addNumberButton: UIButton!
    @IBOutlet var createNewContact:UIButton!
    @IBOutlet var addToExistingContact: UIButton!
    @IBOutlet var clearButtonPressed: UIButton!
    
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
//        phoneNumber.delegate = self
        addNumberButton.isHidden = true
        createNewContact.isHidden = true
        addToExistingContact.isHidden = true
        clearButtonPressed.isHidden = true
        
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        
        if segue.identifier == "NewContact" {
            if let popOverAddNewVC = segue.destination as? AddNewContactViewController, let phoneNumber = sender as? String {
                popOverAddNewVC.receivePhoneNumber = phoneNumber
            }
        }
    }
    }



//MARK: - User Action Methods
extension KeypadViewController{
    @IBAction func numberPressed(_ sender: UIButton) {
        phoneNumber.text?.append("\(sender.tag)")
        
        // Update visibility of addNumberButton
        textFieldDidChangeSelection(phoneNumber)
    }
    
    @IBAction func addNumber(_ sender: UIButton){
        createNewContact.isHidden = false
        addToExistingContact.isHidden = false
        // For show Pop over viewcontroller
        /*
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let popOverVC = storyboard.instantiateViewController(
            withIdentifier: "PopOverViewController")
        
        // Set the presentation style
        popOverVC.modalPresentationStyle = .popover
        
        // Instantiate popover presentation controller
        let popoverPresentationController = popOverVC.popoverPresentationController
        popoverPresentationController?.delegate = self
        
        // Set the source view for the popover (e.g., a button)
        popoverPresentationController?.sourceView = addNumberButton
        
        popoverPresentationController?.sourceRect = addNumberButton.bounds
        
        // Set the preferred content size for the popover
        popOverVC.preferredContentSize = CGSize(width: 200, height: 200)
        
        popoverPresentationController?.permittedArrowDirections = .down
        
        // Present the popover
        present(popOverVC, animated: true, completion: nil)
         */
    }
    
    @IBAction func createNewCont(_ sender: UIButton){
        guard let phoneNumber = phoneNumber.text else {
            return
        }
//        performSegue(withIdentifier: "NewContact", sender: phoneNumber) 
        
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

    
    // Clear Button Action
    @IBAction func clearButtonPressed(_ sender: UIButton){
        guard let text = phoneNumber.text, !text.isEmpty else { return }
        // Remove the last character from the text field
        phoneNumber.text?.removeLast()
        // Update visibility of addNumberButton and createNewContact and addToExistingContact
        textFieldDidChangeSelection(phoneNumber)
    }
    
}


//MARK: - UITextField Delegate Method
extension KeypadViewController: UITextFieldDelegate{
    func textFieldDidChangeSelection(_ textField: UITextField) {
        // Check if the textfield is empty
        if textField.text?.isEmpty ?? true {
            // Hide the button
            addNumberButton.isHidden = true
            
            // Hide the labels
            addToExistingContact.isHidden = true
            createNewContact.isHidden = true
            
            // Hide the clear button
            clearButtonPressed.isHidden = true
        }
        else {
            // Show the button
            addNumberButton.isHidden = false
            clearButtonPressed.isHidden = false
        }
    }
}


//MARK: - UIPopoverPresentationControllerDelegate Methods
extension KeypadViewController: UIPopoverPresentationControllerDelegate {
}
