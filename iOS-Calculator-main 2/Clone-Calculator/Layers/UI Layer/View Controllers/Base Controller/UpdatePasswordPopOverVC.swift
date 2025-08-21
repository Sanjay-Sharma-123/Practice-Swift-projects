//
//  UpdatePasswordPopOverVC.swift
//  Clone-Calculator
//
//  Created by Zencolor on 29/04/24.
//

import UIKit
import MBProgressHUD

protocol UpdatePasswordDelegate{
    func passwordUpdateAlertMessage(title: String, message: String)
}

class UpdatePasswordPopOverVC: UIViewController {
    
    // MARK: - IBOutlet Declarations
    // Update button
    @IBOutlet var updateButton: UIButton!
    @IBOutlet var crossButton: UIButton!
    
    // TextField views
    @IBOutlet var oldPasswordView: UIView!
    @IBOutlet var newPasswordView: UIView!
    @IBOutlet var confirmNewPasswordView: UIView!
    
    
    
    //MARK: - Variable diclarations
    var folderName = "CalciVault"
    var oldPassword = ""
    var newPassword = ""
    var confirmPassword = ""
    var delegate: UpdatePasswordDelegate?
    
    
    
    // MARK: - LifeCycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()

        // Set Constraints for oldPasswordView
        let oldPasswordModel = PasswordUpdateModel(passwordLabel: "Old Password", textFieldPlacehoder: "Enter your old password", warningLabel: "Password does not match old password")
        setConstraints(constraintsView: oldPasswordView, model: oldPasswordModel)
        
        // Set Constraints for newPasswordView
        let newPasswordModel = PasswordUpdateModel(passwordLabel: "New Password", textFieldPlacehoder: "Enter your new password", warningLabel: "Must contain 6+ digits")
        setConstraints(constraintsView: newPasswordView, model: newPasswordModel)
        
        // Set Constraints for confirmNewPasswordView
        let confirmNewPasswordModel = PasswordUpdateModel(passwordLabel: "Confirm Your Password", textFieldPlacehoder: "Enter your confirm password", warningLabel: "Confirm password does not match")
        setConstraints(constraintsView: confirmNewPasswordView, model: confirmNewPasswordModel)
        
        designUpdateButton()

        PasswordUpdateUiView().warningLabel.isHidden = true

    }
    
}

//MARK: - IBAction Methods
extension UpdatePasswordPopOverVC{
    @IBAction func cancelUpdatePassword(sender: UIButton){
        dismiss(animated: true)
    }
    
    
    @IBAction func updatePassword(sender: UIButton){
        //        guard let oldpassword = CalciVaultGlobalFunctions.shared.getPassword(userName: "CalciVault")else{
        //            return
        //        }
        var oldpassword = CalciVaultGlobalFunctions.shared.getPassword(userName: folderName)
           
            if oldpassword == self.oldPassword{
                dismiss(animated: true){
                    MBProgressHUD.showAdded(to: self.view, animated: true)
                    CalciVaultGlobalFunctions.shared.updatePassword(userName: self.folderName, password: self.confirmPassword)
                    MBProgressHUD.hide(for: self.view, animated: true)
                    self.delegate?.passwordUpdateAlertMessage(title: "Success !", message: "Your password successfully updated.")
                }
            }else{
                PasswordUpdateUiView().warningLabel.isHidden = true
                
            }
    }
}


//MARK: - User Defined Functions
extension UpdatePasswordPopOverVC{  
    func setConstraints(constraintsView:  UIView, model: PasswordUpdateModel){
        let PasswordInterfaceDetails = PasswordUpdateUiView(
            frame: constraintsView.bounds,
            passwordUpdateModel: model
        )
        PasswordInterfaceDetails.passwordTextField.delegate = self
        constraintsView.addSubview(PasswordInterfaceDetails)
        
        // Set up constraints for newPasswordDetails
        PasswordInterfaceDetails.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            PasswordInterfaceDetails.topAnchor.constraint(equalTo: constraintsView.topAnchor),
            PasswordInterfaceDetails.leadingAnchor.constraint(equalTo: constraintsView.leadingAnchor),
            PasswordInterfaceDetails.trailingAnchor.constraint(equalTo: constraintsView.trailingAnchor),
            PasswordInterfaceDetails.bottomAnchor.constraint(equalTo: constraintsView.bottomAnchor)
        ])
    }
    //Update button design
    func designUpdateButton(){
//        updateButton.setTitle("Update", for: .normal)
        updateButton.backgroundColor =  UIColor.buttonBackGroundColor.withAlphaComponent(0.5)
        updateButton.tintColor = UIColor.buttonTintColor
        updateButton.layer.cornerRadius = 20
        // Disabled updateButton
        updateButton.isEnabled = false
    }
    
    
    //  Alert message
    func showUpdateMessage(title: String, message: String){
        // Create alertBox
        let alertBox = UIAlertController(title: title, message: message, preferredStyle: .alert)
        // Create alertAction
        let alertAction = UIAlertAction(title: "OK", style: .default)
        // Add alertAction in alertBox
        alertBox.addAction(alertAction)
        // Display on screen
        present(alertBox, animated: true, completion: nil)
    }
    
    func getTextfieldContainer(view: UIView) -> PasswordUpdateUiView?{
        guard let textFieldContainer = view.subviews.first as? PasswordUpdateUiView else {
            return nil
        }
        return textFieldContainer
    }
    
    func gettextfield(view: UIView) -> UITextField?{
        guard let textFieldContainer = view.subviews.first as? PasswordUpdateUiView else {
            return nil
        }
        return textFieldContainer.passwordTextField
    }
    
    func getFieldText(view: UIView) -> String{
        guard let textFieldContainer = view.subviews.first as? PasswordUpdateUiView else {
            return ""
        }
        return textFieldContainer.passwordTextField.text ?? ""
    }
    
    func generateWarning(view: PasswordUpdateUiView?, text: String, confirmPassword: String){
        guard let view = view else {
            return
        }
        if text.count > 5 {
            view.warningLabel.isHidden = true
//            if !confirmPassword.isEmpty && confirmPassword == text{
//                
//            }
        } else {
            view.warningLabel.isHidden = false
        }
    }
    
}



//MARK: - UITextField Method
extension UpdatePasswordPopOverVC: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        let newPasswordTextField = getTextfieldContainer(view: self.newPasswordView)
        let confirmPasswordTextField = getTextfieldContainer(view: self.confirmNewPasswordView)
        let oldPasswordTextField = getTextfieldContainer(view: self.oldPasswordView)
        // Use a switch statement to handle different text fields
       
        switch textField {
        case oldPasswordTextField?.passwordTextField:
            oldPassword = (textField.text! as NSString).replacingCharacters(in: range, with: string)
            
        case newPasswordTextField?.passwordTextField:
            newPassword = (textField.text! as NSString).replacingCharacters(in: range, with: string)
            generateWarning(view: newPasswordTextField, text: newPassword, confirmPassword: confirmPassword)
            
        case confirmPasswordTextField?.passwordTextField:
            confirmPassword = (textField.text! as NSString).replacingCharacters(in: range, with: string)
            if confirmPassword == newPasswordTextField?.passwordTextField.text {
                confirmPasswordTextField?.warningLabel.isHidden =  true
            } else {
                confirmPasswordTextField?.warningLabel.isHidden =  false
            }
            
        default:
            break
        }
    
        // Enable or disable update button
        if newPassword == confirmPassword && newPassword.count > 5 && !oldPassword.isEmpty {
            updateButton.isEnabled = true
            updateButton.backgroundColor = UIColor.buttonBackGroundColor.withAlphaComponent(1.0)
        } else {
            updateButton.isEnabled = false
            updateButton.backgroundColor =  UIColor.buttonBackGroundColor.withAlphaComponent(0.5)
        }

        return true
    }
}
