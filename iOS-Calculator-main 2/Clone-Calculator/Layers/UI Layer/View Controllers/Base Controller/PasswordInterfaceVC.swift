//
//  PasswordInterfaceVC.swift
//  Clone-Calculator
//
//  Created by Zencolor on 10/04/24.
//

import UIKit
import Security

class PasswordInterfaceVC: UIViewController {

    //MARK: - IBOutlets Declarations
    @IBOutlet var newPassword: UITextField!
    @IBOutlet var newPasswordEyeButton: UIButton!
    @IBOutlet var newPasswordView: UIView!
    @IBOutlet var confirmPassword: UITextField!
    @IBOutlet var confirmPasswordEyeButton: UIButton!
    @IBOutlet var continueButton: UIButton!
    @IBOutlet var confirmPasswordView: UIView!
    @IBOutlet var newPasswordLabel: UILabel!
    @IBOutlet var confirmPasswordLabel: UILabel!
    
    
    //MARK: - Variable Declarations
    let eyeImage = UIImage(systemName: "eye", withConfiguration: UIImage.SymbolConfiguration(scale: .medium))
    
    let eyeSlashImage = UIImage(systemName: "eye.slash", withConfiguration: UIImage.SymbolConfiguration(scale: .medium))
    
    var isEyeOrSlashPassword: Bool = false
    var isEyeOrSlashConfirmPassword: Bool = false
    
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let textAttributes = [NSAttributedString.Key.foregroundColor: UIColor.titleColor,
                              NSAttributedString.Key.font: UIFont.systemFont(ofSize: 20, weight: .bold)]
        navigationController?.navigationBar.titleTextAttributes = textAttributes
        self.newPassword.delegate = self
        self.confirmPassword.delegate = self
        self.continueButton.tintColor = UIColor.buttonTintColor
        continueButtonIsNotEnabled()
        self.newPasswordLabel.isHidden = true
        self.confirmPasswordLabel.isHidden = true
        newPassword.isSecureTextEntry = true
        confirmPassword.isSecureTextEntry = true
        viewDesign()
    }
    
}


//MARK: - User Action Methods
extension PasswordInterfaceVC{
    func continueButtonIsEnabled(){
        self.continueButton.isEnabled = true
        self.continueButton.backgroundColor = UIColor.buttonBackGroundColor.withAlphaComponent(1.0)
    }
    
    func continueButtonIsNotEnabled(){
        self.continueButton.isEnabled = false
        self.continueButton.backgroundColor = UIColor.buttonBackGroundColor.withAlphaComponent(0.5)
    }
    
    func showAlertMessage(title: String, message: String){
            // Create alertBox
            let alertBox = UIAlertController(title: title, message: message, preferredStyle: .alert)
            // Create alertAction
            let alertAction = UIAlertAction(title: "OK", style: .default, handler: nil)
            // Add alertAction in alertBox
            alertBox.addAction(alertAction)
            // Display on screen
            present(alertBox, animated: true, completion: nil)
    }
    
    func viewDesign(){
        newPassword.borderStyle = .none
        newPasswordView.layer.borderWidth = 0.5
        newPasswordView.layer.cornerRadius = 10
        confirmPassword.borderStyle = .none
        confirmPasswordView.layer.borderWidth = 0.5
        confirmPasswordView.layer.cornerRadius = 10
        continueButton.layer.cornerRadius = 23
    }
    
}


//MARK: - IBAction Methods
extension PasswordInterfaceVC{
    //Click on confirm password button
    @IBAction func confirmPassword(_ sender: UIButton){
        CalciVaultGlobalFunctions.shared.savePassword(userName: "CalciVault", password: confirmPassword.text!)
        guard let caculatorVC = self.storyboard?.instantiateViewController(withIdentifier: "caculator") as? ExtendedController else{
            return
        }

        self.navigationController?.pushViewController(caculatorVC, animated: true)
    }
    
    //Click on info bar button item
    @IBAction func alertInfo(_ sender: UIBarButtonItem){
        showAlertMessage(title: alertTitle, message: alertMessage)
    }
    
    //Click on newPassword eye button
    @IBAction func newPasswordEyeToggleButton(_ sender: UIButton){
        isEyeOrSlashPassword.toggle()
        if isEyeOrSlashPassword{
            newPassword.isSecureTextEntry = false
            
            newPasswordEyeButton.setImage(eyeImage, for: .normal)
            
        }
        else{
            newPassword.isSecureTextEntry = true
            newPasswordEyeButton.setImage(eyeSlashImage, for: .normal)
        }
    }
    
    //Click on confirmPassword eye button
    @IBAction func confirmPasswordEyeToggleButton(_ sender: UIButton){
        isEyeOrSlashConfirmPassword.toggle()
        if isEyeOrSlashConfirmPassword{
            confirmPassword.isSecureTextEntry = false
            confirmPasswordEyeButton.setImage(eyeImage, for: .normal)
        }
        else{
            confirmPassword.isSecureTextEntry = true
            confirmPasswordEyeButton.setImage(eyeSlashImage, for: .normal)
        }
        
        
    }
}


//MARK: - UITextfieldDelegate Method
extension PasswordInterfaceVC: UITextFieldDelegate{
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == newPassword { 
            // Calculate the new text after the user's input
            let newText = (newPassword.text! as NSString).replacingCharacters(in: range, with: string)
            // Check if the new text length is less than 6
            if newText.count >= 6 {
                newPasswordLabel.isHidden = true
            } else {
                newPasswordLabel.isHidden = false
                continueButtonIsNotEnabled()
            }
        } else if textField == confirmPassword {
            // Check if confirmPassword matches newPassword
            let newPasswordText = newPassword.text ?? ""
            let newText = (confirmPassword.text! as NSString).replacingCharacters(in: range, with: string)
            if newText == newPasswordText && !newPasswordText.isEmpty{
                confirmPasswordLabel.isHidden = true
                continueButtonIsEnabled()
    
                
            } else {
                confirmPasswordLabel.isHidden = false
                continueButtonIsNotEnabled()
            }
        }
        
       
        return true
    }
}
