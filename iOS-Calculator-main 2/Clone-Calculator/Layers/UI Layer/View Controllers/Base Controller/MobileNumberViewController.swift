//
//  MobileNumberViewController.swift
//  Clone-Calculator
//
//  Created by Zencolor on 22/08/24.
//

import UIKit


//MARK: - Structure Declaration
struct Country: Codable {
    let countryName: String
    let mobileCode: String
    let flag: String
    let code: String
    
    enum CodingKeys: String, CodingKey {
        case countryName = "name"
        case mobileCode = "dial_code"
        case flag
        case code
    }
}



class MobileNumberViewController: UIViewController {
    
    // MARK: - IBOutlet Declarations
    @IBOutlet var titleLabel: UILabel!
    @IBOutlet var countryImage: UIImageView!
    @IBOutlet var countryImgName: UILabel!
    @IBOutlet var countryNameButton: UIButton!
    @IBOutlet var mobileNumberTextField: UITextField!
    @IBOutlet var continueButton: UIButton!
    @IBOutlet var countryCodeTextField: UITextField!
    @IBOutlet var numberDetailsStackView: UIStackView!
    @IBOutlet var countrycodeStackView: UIStackView!
    @IBOutlet var numberStackNumber: UIStackView!
    @IBOutlet var warningLabel: UILabel!
    
    

    // MARK: - Variable Declaration
    var countryName = "India"
    var countrycode = "91"
    var countriesData: [Country] = []
    
    
    
    // MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.titleLabel.textColor = UIColor.titleColor
        self.continueButton.backgroundColor = UIColor.buttonBackGroundColor
        self.continueButton.tintColor = .buttonTintColor
        self.countryNameButton.tintColor = UIColor.buttonBackGroundColor
        self.warningLabel.isHidden = true
        if !loadCountries()!.isEmpty{
            countriesData = loadCountries()!
        }
        countryCodeTextField.borderStyle = .none
        mobileNumberTextField.borderStyle = .none
        self.mobileNumberTextField.delegate = self
        self.countryCodeTextField.delegate = self
        self.mobileNumberTextField.becomeFirstResponder()
        self.continueButton.layer.cornerRadius = 20
        self.continueButton.isEnabled = false
        self.continueButton.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.5)
        insertCountryDetails(name: countryName)
        self.countryCodeTextField.text = countrycode
    }
    
    
    
    //MARK: - User Defined Function
    func insertCountryDetails(name: String){
        if let matchingCountryName = countriesData.first(where: { $0.countryName == name}) {
            self.countryImgName.text = matchingCountryName.countryName
            self.countryImage.image = imageFromEmoji(emoji: matchingCountryName.flag, size: 100)
            self.countryCodeTextField.text = matchingCountryName.mobileCode.replacingOccurrences(of: "+", with: "")
        }
    }
    
    func loadCountries() -> [Country]? {
        if let url = Bundle.main.url(forResource: "countries", withExtension: "json") {
            do {
                let data = try Data(contentsOf: url)
                let decoder = JSONDecoder()
                let countries = try decoder.decode([Country].self, from: data)
                return countries
            } catch {
                print("Error decoding JSON: \(error)")
            }
        }
        return nil
    }
    
    
    func imageFromEmoji(emoji: String, size: CGFloat) -> UIImage? {
        let label = UILabel()
        label.text = emoji
        label.font = UIFont.systemFont(ofSize: size)
        label.sizeToFit()
        
        UIGraphicsBeginImageContextWithOptions(label.bounds.size, false, 0.0)
        if let context = UIGraphicsGetCurrentContext() {
            label.layer.render(in: context)
        }
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return image
    }
    
   
    
    // MARK: - IBAction Methods
    @IBAction func countryCodeButtonTapped(_ sender: UIButton) {
        guard let countryDetailsPopOver = self.storyboard?.instantiateViewController(identifier: "countryDetailsTableVC") as? CountryDetailsTableViewController else {
            return
        }
        countryDetailsPopOver.delegate = self
        countryDetailsPopOver.countriesData = self.countriesData
        countryDetailsPopOver.selectedCountryCode = "+\(countrycode)"
        countryDetailsPopOver.modalPresentationStyle = .popover
        let countryDetailsNavigationController = UINavigationController(rootViewController: countryDetailsPopOver)
        present(countryDetailsNavigationController, animated: true)
    }
    
    @IBAction func continueButtonTapped(_ sender: UIButton) {
        let phoneNumber = "\(countrycode)\(mobileNumberTextField.text ?? "")" 
        CalciVaultGlobalFunctions.shared.sendOTPToMobileNumber(phoneNumber: phoneNumber) { success in
            if success {
                print("OTP sent successfully.")
                // Handle success (e.g., update UI, proceed to the next step)
            } else {
                print("Failed to send OTP.")
                // Handle failure (e.g., show an error message to the user)
            }
        }



        
        // Transition to OTP Verification View Controller
        self.mobileNumberTextField.resignFirstResponder()
        guard let otpVerificationPopOver = self.storyboard?.instantiateViewController(identifier: "otpvarificationVC") as? OTPVarificationViewController else {
            return
        }
        otpVerificationPopOver.mobileNumber = phoneNumber
        otpVerificationPopOver.modalPresentationStyle = .popover
        let otpVerificationNavigationController = UINavigationController(rootViewController: otpVerificationPopOver)
        present(otpVerificationNavigationController, animated: true)
    }
}

// MARK: - CountryDetailsTableViewControllerDelegate Method
extension MobileNumberViewController: CountryDetailsTableViewControllerDelegate {
    func updateCountryMobileNumberCode(countryCode: String, countryName: String) {
        self.countrycode = countryCode
        self.countryName = countryName
        insertCountryDetails(name: countryName)
    }
}

// MARK: - UITextField Delegate Method
extension MobileNumberViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // Get the updated text after the current edit
        let currentText = (textField.text ?? "") as NSString
        let updatedText = currentText.replacingCharacters(in: range, with: string)
        
        // Determine the updated text for both text fields
        let updatedMobileNumber = textField == mobileNumberTextField ? updatedText : mobileNumberTextField.text ?? ""
        let updatedCountryCode = textField == countryCodeTextField ? updatedText : countryCodeTextField.text ?? ""
        
        // Check if the updatedCountryCode matches any country's mobile code
        if textField == countryCodeTextField {
            if let matchingCountryName = countriesData.first(where: { $0.mobileCode == "+\(updatedCountryCode)" }) {
                self.countryImgName.text = matchingCountryName.countryName
                self.countryImage.image = imageFromEmoji(emoji: matchingCountryName.flag, size: 100)
                self.warningLabel.isHidden = true
            } else {
                self.countryImgName.text = "Select country --->"
                self.countryImage.image = nil
                self.warningLabel.isHidden = false
            }
        }
        
        // Check if both conditions are met to enable the button
        if updatedMobileNumber.count >= 4 && updatedCountryCode.count >= 1 && self.warningLabel.isHidden == true {
            continueButton.isEnabled = true
            continueButton.backgroundColor = UIColor.buttonBackGroundColor.withAlphaComponent(1.0)
        } else {
            continueButton.isEnabled = false
            continueButton.backgroundColor = UIColor.buttonBackGroundColor.withAlphaComponent(0.5)
        }
        
        // Allow the change
        return true
    }

}
