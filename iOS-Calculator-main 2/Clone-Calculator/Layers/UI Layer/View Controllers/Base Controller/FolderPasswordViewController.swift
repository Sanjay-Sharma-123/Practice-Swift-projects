//
//  FolderPasswordViewController.swift
//  Clone-Calculator
//
//  Created by Zencolor on 27/06/24.
//

import UIKit

protocol FolderPasswordViewControllerDelegate{
    func savePasswordUpdate(title: String, message: String)
}



class FolderPasswordViewController: UIViewController {

    //MARK: - IBOutlet Declarations
    @IBOutlet var passwordLabel: UILabel!
    @IBOutlet var confirmPasswordLabel: UILabel!
    @IBOutlet var passwordTextField: UITextField!
    @IBOutlet var confirmPasswordTextField: UITextField!
    @IBOutlet var passwordEyeButton: UIButton!
    @IBOutlet var confirmPasswordEyeButton: UIButton!
    @IBOutlet var popOverCancelButton: UIButton!
    @IBOutlet var continueButton: UIButton!
    @IBOutlet var passwordView: UIView!
    @IBOutlet var confirmPasswordView: UIView!
    @IBOutlet var folderNameHeading: UILabel!
    
    
    
    //MARK: - Variable Declarations
    var delegate: FolderPasswordViewControllerDelegate? = nil
    var folderPath: URL? =  nil
    var folderDirectory: URL? = nil
    var isPasswordEyeButtonToggle: Bool = false
    var isConfirmPasswordEyeButtonToggle: Bool = false
    var isForgotPassword = false
    let eyeImage = UIImage(systemName: "eye", withConfiguration: UIImage.SymbolConfiguration(scale: .medium))?.withRenderingMode(.alwaysTemplate)
    
    let eyeSlashImage = UIImage(systemName: "eye.slash", withConfiguration: UIImage.SymbolConfiguration(scale: .medium))?.withRenderingMode(.alwaysTemplate)
    
    let cancelButtonImage = UIImage(systemName: "xmark", withConfiguration: UIImage.SymbolConfiguration(scale: .medium))?.withRenderingMode(.alwaysTemplate)
    
    
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        folderNameHeading.font = UIFont.boldSystemFont(ofSize: 18)
        self.continueButton.backgroundColor = UIColor.buttonBackGroundColor.withAlphaComponent(0.5)
        self.continueButton.tintColor = UIColor.buttonTintColor
        self.folderNameHeading.text = folderPath?.lastPathComponent
        self.passwordTextField.delegate = self
        self.passwordTextField.becomeFirstResponder()
        self.confirmPasswordTextField.delegate = self
        self.confirmPasswordTextField.becomeFirstResponder()
        self.continueButton.isEnabled = false
        self.passwordLabel.isHidden = true
        self.confirmPasswordLabel.isHidden = true
        self.passwordTextField.isSecureTextEntry = true
        self.confirmPasswordTextField.isSecureTextEntry = true
        self.passwordEyeButton.setImage(eyeSlashImage, for: .normal)
        self.passwordEyeButton.tintColor = UIColor.gray
        self.confirmPasswordEyeButton.tintColor = UIColor.gray
        self.confirmPasswordEyeButton.setImage(eyeSlashImage, for: .normal)
        self.popOverCancelButton.setImage(cancelButtonImage, for: .normal)
        viewsDesign()
        
    }

    
    
    //MARK: - IBAction Methods
    @IBAction func passwordEyeButtonClicked(_ sender: UIButton){
        isPasswordEyeButtonToggle.toggle()
        if isPasswordEyeButtonToggle{
            passwordTextField.isSecureTextEntry = false
            passwordEyeButton.setImage(eyeImage, for: .normal)
        }
        else{
            passwordTextField.isSecureTextEntry = true
            passwordEyeButton.setImage(eyeSlashImage, for: .normal)
        }
    }
    
    @IBAction func confirmPasswordEyeButtonClicked(_ sender: UIButton){
        isConfirmPasswordEyeButtonToggle.toggle()
        if isConfirmPasswordEyeButtonToggle{
            confirmPasswordTextField.isSecureTextEntry = false
            confirmPasswordEyeButton.setImage(eyeImage, for: .normal)
        }
        else{
            confirmPasswordTextField.isSecureTextEntry = true
            confirmPasswordEyeButton.setImage(eyeSlashImage, for: .normal)
        }
    }
    
    @IBAction func continueButtonClicked(_ sender: UIButton){
        let name = "\(folderDirectory!.lastPathComponent)_\(folderPath!.lastPathComponent)"
        if let updatePassword = confirmPasswordTextField.text{
            if isForgotPassword{
                CalciVaultGlobalFunctions.shared.updatePassword(userName: name, password: updatePassword)
                dismiss(animated: true){
                    self.delegate?.savePasswordUpdate(title: "Update !", message: "Your folder password updated successfully.")
                }
            }
            else{
                CalciVaultGlobalFunctions.shared.savePassword(userName: name, password: updatePassword)
                dismiss(animated: true){
                    self.delegate?.savePasswordUpdate(title: "Update !", message: "Your folder password created successfully.")
                }
            }
        }
        
    }
    
    @IBAction func folderPopoverCancelButtonClicked(_ sender: UIButton){
        dismiss(animated: true)
    }
    
    
    //MARK: - User Defined Methods
    func viewsDesign(){
        passwordTextField.borderStyle = .none
        passwordView.layer.borderWidth = 0.5
        passwordView.layer.cornerRadius = 10
        confirmPasswordTextField.borderStyle = .none
        confirmPasswordView.layer.borderWidth = 0.5
        confirmPasswordView.layer.cornerRadius = 10
        continueButton.layer.cornerRadius = 23
    }
    
    func showAlertMessage(title: String, message: String) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: "OK", style: .default, handler: nil)
        alertController.addAction(okAction)
        present(alertController, animated: true, completion: nil)
    }
    
}


//MARK: - UITextField Delegate Methods
extension FolderPasswordViewController: UITextFieldDelegate{
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == passwordTextField {
            // Calculate the new text after the user's input
            let newText = (passwordTextField.text! as NSString).replacingCharacters(in: range, with: string)
            // Check if the new text length is less than 6
            if newText.count >= 6 {
                passwordLabel.isHidden = true
            } else {
                passwordLabel.isHidden = false
                continueButton.isEnabled = false
                continueButton.backgroundColor = UIColor.buttonBackGroundColor.withAlphaComponent(0.5)
            }
        } else if textField == confirmPasswordTextField {
            // Check if confirmPassword matches newPassword
            let newPasswordText = passwordTextField.text ?? ""
            let newText = (confirmPasswordTextField.text! as NSString).replacingCharacters(in: range, with: string)
            if newText == newPasswordText && !newPasswordText.isEmpty{
                confirmPasswordLabel.isHidden = true
                continueButton.isEnabled = true
                continueButton.backgroundColor = UIColor.buttonBackGroundColor.withAlphaComponent(1.0)
                
            } else {
                confirmPasswordLabel.isHidden = false
                continueButton.isEnabled = false
                continueButton.backgroundColor = UIColor.buttonBackGroundColor.withAlphaComponent(0.5)
            }
        }
        
        
        return true
    }
}
