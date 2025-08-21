//
//  KeypadViewController.swift
//  PhoneApp
//
//  Created by Zencolor on 04/03/24.
//

import UIKit
  
class KeypadViewController: UIViewController{
    
    //MARK: - Decalration of IBOutlets
    @IBOutlet var phoneNumber: UITextField!
    @IBOutlet var addNumberButton: UIButton!
    @IBOutlet var clearButtonPressed: UIButton!
    
    
    //MARK: - Variable Decaration
    
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        addNumberButton.isHidden = true
        clearButtonPressed.isHidden = true
    }

    }



//MARK: - IBAction Methods
extension KeypadViewController{
    
    @IBAction func numberPressed(_ sender: UIButton) {
        phoneNumber.text?.append("\(sender.tag)")
        
        // Update visibility of addNumberButton
        textFieldDidChangeSelection(phoneNumber)
    }
    
    @IBAction func addNumber(_ sender: UIButton){
        
        guard let popOverVC = self.storyboard?.instantiateViewController(withIdentifier: "PopOverVC") as? popOverVc  else{
            return
        }
        
        popOverVC.phoneNumber = phoneNumber.text
        // Set the presentation style
        popOverVC.modalPresentationStyle = .popover
        
        // Instantiate popover presentation controller
        let popoverPresentationController = popOverVC.popoverPresentationController
        popoverPresentationController?.delegate = self
        
        // Set the source view for the popover (e.g., a button)
        popoverPresentationController?.sourceView = addNumberButton
        
        popoverPresentationController?.sourceRect = addNumberButton.bounds
        
        // Set the preferred content size for the popover
        popOverVC.preferredContentSize = CGSize(width: 200, height: 80)
//        popOverVC.popoverPresentationController?.permittedArrowDirections = UIPopoverArrowDirection(rawValue: 0)
        
        // Present the popover
        present(popOverVC, animated: true, completion: nil)
        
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
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return UIModalPresentationStyle.none
    }
}

//MARK: - ContactUpdateDelegate Methods
extension KeypadViewController: ContactUpdatedDelegate{
    func didAddNewContact() {
    
    }
    
    func didUpdateContact() {
        
    }
    
    
}
