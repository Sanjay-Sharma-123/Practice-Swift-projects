//
//  PasswordUpdateUiView.swift
//  Clone-Calculator
//
//  Created by Zencolor on 30/04/24.
//

import UIKit

class PasswordUpdateUiView: UIView{
    
    //MARK: - IBOutlet Declarations
    @IBOutlet var label: UILabel!
    @IBOutlet var passwordTextField: UITextField!
    @IBOutlet var eyeButton: UIButton!
    @IBOutlet var warningLabel: UILabel!
    @IBOutlet var textFieldAndButtonView: UIView!
    
    // MARK: - Variable Declarations
    let eyeImage = UIImage(systemName: "eye", withConfiguration: UIImage.SymbolConfiguration(scale: .medium))
    let eyeSlashImage = UIImage(systemName: "eye.slash", withConfiguration: UIImage.SymbolConfiguration(scale: .medium))
    
    var isEyeButton: Bool = false
    
    
    // MARK: - Initialization
    init(frame: CGRect, passwordUpdateModel: PasswordUpdateModel) {
        super.init(frame: frame)
        viewInit()
        label.text = passwordUpdateModel.passwordLabel
        warningLabel.text = passwordUpdateModel.warningLabel
        
        // Set placeholder and their color
        passwordTextField.attributedPlaceholder = NSAttributedString(
            string: passwordUpdateModel.textFieldPlacehoder,
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray])
        
        // Set border of the textField and eye button
        textFieldAndButtonView.layer.borderWidth = 0.4
        textFieldAndButtonView.layer.cornerRadius = 10
        
        // TextField secure text entry
        passwordTextField.isSecureTextEntry = true
        
        // Set an eye image and their tint color
        eyeButton.setImage(eyeSlashImage, for: .normal)
        eyeButton.tintColor = UIColor.gray
        
        // Hide warning labels
        warningLabel.isHidden = true
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        viewInit()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        viewInit()
    }
    
    
    //MARK: - IBAction Methods
    @IBAction func eyeButtonToggle(sender: UIButton){
        isEyeButton.toggle()
        if isEyeButton {
            eyeButton.setImage(eyeImage, for: .normal)
            passwordTextField.isSecureTextEntry = false
        }else{
            eyeButton.setImage(eyeSlashImage, for: .normal)
            passwordTextField.isSecureTextEntry = true
        }
    }
    
    
    //MARK: - User defind functions
    func viewInit(){
        let xibView = Bundle.main.loadNibNamed("PasswordUpdateUiView", owner: self, options: nil)![0] as!  UIView
        xibView.frame = self.bounds
        addSubview(xibView)
    }
    
}
