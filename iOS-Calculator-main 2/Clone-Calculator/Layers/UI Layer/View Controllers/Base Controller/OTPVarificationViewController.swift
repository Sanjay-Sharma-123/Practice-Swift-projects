//
//  OTPVarificationViewController.swift
//  Clone-Calculator
//
//  Created by Zencolor on 22/08/24.
//

import UIKit

protocol OTPVarificationVCDelegate{
    func dismissOTPVarificatinVC(path: Content)
}


class OTPVarificationViewController: UIViewController{

    //MARK: - IBOutlet Declarations
    @IBOutlet var titleLabel: UILabel!
    @IBOutlet var otpNumberLabel: UILabel!
    @IBOutlet var otpDigitsStackView: UIStackView!
    @IBOutlet var otpDigitsTextField: [UITextField]!
    @IBOutlet var warningLabel: UILabel!
    @IBOutlet var resendOTPButton: UIButton!
    @IBOutlet var verifyAndContinueButton: UIButton!
    
    
    
    //MARK: - Variable Declaration
    var mobileNumber = ""
    var isForgotPassword = false
    var path: Content?
    var OTPVarificationDelegate: OTPVarificationVCDelegate?
    
    
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.titleLabel.textColor = UIColor.titleColor
        self.verifyAndContinueButton.tintColor = UIColor.buttonTintColor
        self.verifyAndContinueButton.backgroundColor = UIColor.buttonBackGroundColor
        self.verifyAndContinueButton.isEnabled = false
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Back", style: .plain, target: self, action: #selector(backBarButton))
        otpDigitsTextField[0].becomeFirstResponder()
        for (index, textField) in otpDigitsTextField.enumerated() {
            textField.delegate = self
            textField.keyboardType = .numberPad
            textField.tag = index + 1
        }
        
        verifyAndContinueButton.layer.cornerRadius = 20
        warningLabel.isHidden = true
        warningLabel.textColor = .red
        otpNumberLabel.text = "Enter the OTP sent to \(mobileNumber)"
    }
    
    
    //MARK: - UDF Functions
    func getOtpFromUser() -> String{
        var otp = ""
        for textfields in otpDigitsTextField{
            otp += textfields.text!
        }
        
        return otp
    }
    
    
    func proceedToPasswordInterface() {
        //        guard let passwordInterfacePopOver = self.storyboard?.instantiateViewController(identifier: "PasswordInterfaceVC") as? PasswordInterfaceVC else {
        //            return
        //        }
        //
        //        passwordInterfacePopOver.modalPresentationStyle = .popover
        //        let otpVarificationNavigationController = UINavigationController(rootViewController: passwordInterfacePopOver)
        //        present(otpVarificationNavigationController, animated: true)
//        CalciVaultGlobalFunctions.shared.savePassword(userName: "CalciVaultMobileNumber", password: mobileNumber)
        if isForgotPassword{
//            createPassword(folderPath: path!)
            dismiss(animated: true)
            self.OTPVarificationDelegate?.dismissOTPVarificatinVC(path: path!)
        }
        else{
            guard let caculatorVC = self.storyboard?.instantiateViewController(withIdentifier: "caculator") as? ExtendedController else{
                return
            }
            caculatorVC.modalPresentationStyle = .overFullScreen
            
            self.navigationController?.present(caculatorVC, animated: true)
        }
    }
    
    
    
    
    //MARK: - IBAction Methods
    @IBAction func resendOTP(_ sender: UIButton){
        CalciVaultGlobalFunctions.shared.sendOTPToMobileNumber(phoneNumber: mobileNumber) { success in
            if success {
                print("OTP sent successfully.")
                // Handle success (e.g., update UI, proceed to the next step)
            } else {
                print("Failed to send OTP.")
                // Handle failure (e.g., show an error message to the user)
            }
        }
    }
    
    
    @IBAction func verifyAndContinueButtonTapped(_ sender: UIButton){
        
        // Example usage after receiving OTP
        let phoneNumber = mobileNumber
        let enteredOTP = getOtpFromUser()// Replace this with the OTP entered by the user
        CalciVaultGlobalFunctions.shared.verifyTheOTP(for: phoneNumber, enteredOTP: enteredOTP) { success in
            if success {
                // Perform actions for successful OTP verification
                self.proceedToPasswordInterface()
                self.warningLabel.isHidden = true
            } else {
                // Perform actions for failed OTP verification
                self.warningLabel.isHidden = false
            }
        }

        
    }
    
    
    //MARK: - Objective C Methods
    @objc func backBarButton(sender: UIBarButtonItem){
        dismiss(animated: true)
    }

}



//MARK: - UITextField Delegate Method
extension OTPVarificationViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        // Handle backspace
        if string.isEmpty && range.length == 1 {
            textField.text = ""
            
            let previousTag = textField.tag - 1
            if let previousResponder = textField.superview?.viewWithTag(previousTag) as? UITextField {
                previousResponder.becomeFirstResponder()
                self.verifyAndContinueButton.isEnabled = false
                self.verifyAndContinueButton.backgroundColor = UIColor.buttonBackGroundColor.withAlphaComponent(0.5)
            }
            return false
        }
        
        // Handle forward typing and already existing digit
        if let text = textField.text, text.count >= 1 {
            let nextTag = textField.tag + 1
            if let nextResponder = textField.superview?.viewWithTag(nextTag) as? UITextField {
                nextResponder.text = string
                nextResponder.becomeFirstResponder()
                self.verifyAndContinueButton.isEnabled = false
                self.verifyAndContinueButton.backgroundColor = UIColor.buttonBackGroundColor.withAlphaComponent(0.5)
            } else {
                // If it's the last text field, resign first responder and enable the button
                textField.text = string
                textField.resignFirstResponder()
                self.verifyAndContinueButton.isEnabled = true
                self.verifyAndContinueButton.backgroundColor = UIColor.buttonBackGroundColor.withAlphaComponent(1.0)
            }
            return false
        }
        
        // Handle normal typing when there's no existing digit
        if let text = textField.text, text.count < 1, string.count > 0 {
            textField.text = string
            
            let nextTag = textField.tag + 1
            if let nextResponder = textField.superview?.viewWithTag(nextTag) as? UITextField {
                nextResponder.becomeFirstResponder()
                self.verifyAndContinueButton.isEnabled = false
                self.verifyAndContinueButton.backgroundColor = UIColor.buttonBackGroundColor.withAlphaComponent(0.5)
            } else {
                // If it's the last text field, resign first responder and enable the button
                textField.resignFirstResponder()
                self.verifyAndContinueButton.isEnabled = true
                self.verifyAndContinueButton.backgroundColor = UIColor.buttonBackGroundColor.withAlphaComponent(1.0)
            }
            return false
        }
        
        return true
    }
}



//MARK: - UIPopoverPresentationControllerDelegate Method
extension OTPVarificationViewController: UIPopoverPresentationControllerDelegate {
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return .none
    }
}


