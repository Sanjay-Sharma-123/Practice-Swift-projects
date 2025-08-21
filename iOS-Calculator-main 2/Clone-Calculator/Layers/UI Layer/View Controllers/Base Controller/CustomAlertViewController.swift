//
//  CustomAlertViewController.swift
//  Clone-Calculator
//
//  Created by Zencolor on 01/07/24.
//

import UIKit
import MBProgressHUD
import CryptoKit


protocol CustomAlertViewControllerDelegate: AnyObject{
    func showUpdateMessage(title: String, message: String)
    func renamefolder(folderUrl: Content, folderName: String, oldFolderName: String, name: String)
    func renameProtectedFolder(folderUrl: Content)
    func createNewFolder(NewFolderName: String)
    func isCorrectPasswordEnterDirectory(folderUrl: Content)
    func deleteProtectedFolder(folderUrl: Content)
    func protectedFolderDuplicate(path: Content)
    func copyProtectedFolder(path: Content)
    func moveProtectedFolder(path: Content)
    func shareProtectedFolder(path: Content)
    func forgotPassword(path: Content)
}

enum TypeOfAlert {
    case remove
    case deleteFolder
    case rename
    case newFolder
    case folderPasswordOpen
    case folderProtectedRename
    case duplicate
    case copyProtectedFolder
    case moveProtectedFolder
    case share
}

class CustomAlertViewController: UIViewController {
    //MARK: - IBOutlet Declarations
    @IBOutlet var titleLabel: UILabel!
    @IBOutlet var textFieldAndEyeButtonView: UIView!
    @IBOutlet var dataTextField: UITextField!
    @IBOutlet var eyeImageButton: UIButton!
    @IBOutlet var warningLabel: UILabel!
    @IBOutlet var cancelButton: UIButton!
    @IBOutlet var doneButton: UIButton!
    @IBOutlet var cancelButtonSV: UIStackView!
    @IBOutlet var doneButtonSV: UIStackView!
    @IBOutlet var mainStackView: UIStackView!
    @IBOutlet var forgotPasswordButton: UIButton!
    
    
    
    //MARK: - Variable Declarations
    var completionHandler: ((Bool) -> Void)?
    
    var titleLbl: String? = nil
    var textFieldPlaceholder: String? = nil
    var warningLbl: String? = nil
    var mode: TypeOfAlert? = nil
    var directoryUrl: URL? = nil
    var directoryContents: Content? = nil
    var delegate: CustomAlertViewControllerDelegate?
    var isEyeButtonToggle: Bool = false
    var isMultipleSection: Bool = false
    var key: SymmetricKey? = nil
    let eyeImage = UIImage(systemName: "eye", withConfiguration: UIImage.SymbolConfiguration(scale: .medium))?.withRenderingMode(.alwaysTemplate)
    
    let eyeSlashImage = UIImage(systemName: "eye.slash", withConfiguration: UIImage.SymbolConfiguration(scale: .medium))?.withRenderingMode(.alwaysTemplate)
    
    
    
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        if mode == .newFolder{
            forgotPasswordButton.isHidden = true
        }
        self.titleLabel.numberOfLines = 0
        self.titleLabel.lineBreakMode = .byWordWrapping
        let buttonTitle = "Forgot Password?"
        let attributes: [
            NSAttributedString.Key: Any] = [.underlineStyle: NSUnderlineStyle.single.rawValue
            ]
        let attributedTitle = NSAttributedString(string: buttonTitle, attributes: attributes)
        forgotPasswordButton.setAttributedTitle(attributedTitle, for: .normal)
        
        self.alertChanges()
        self.uiDesign()
        self.doneButtonIsNotEnabled()
        self.dataTextField.becomeFirstResponder()
        self.dataTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
    }
    
    
    //MARK: - User Defined Functions
    @objc func textFieldDidChange(_ textField: UITextField) {
        textField.text = textField.text?.lowercased()
    }
    
    func uiDesign(){
        self.titleLabel.text = titleLbl
        self.cancelButton.tintColor =  UIColor.white
        self.cancelButton.backgroundColor =  UIColor.red.withAlphaComponent(1.0)
        self.cancelButton.layer.cornerRadius = 10
        self.doneButton.tintColor = UIColor.white
        self.doneButton.layer.cornerRadius = 10
        self.dataTextField.delegate = self
        self.dataTextField.borderStyle = .none
        self.warningLabel.text = warningLbl
        self.warningLabel.textColor = UIColor.red
        self.warningLabel.isHidden = true
        self.textFieldAndEyeButtonView.layer.borderWidth = 0.5
        self.textFieldAndEyeButtonView.layer.cornerRadius = 10
    }
    
    func doneButtonIsEnabled(){
        self.doneButton.isEnabled = true
        self.doneButton.backgroundColor = UIColor.systemBlue.withAlphaComponent(1.0)
    }
    
    func doneButtonIsNotEnabled(){
        self.doneButton.isEnabled = false
        self.doneButton.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.3)
    }
    
    func getPassword(directoryUrl: URL,  folderUrl: URL) -> String{
        let name = "\(directoryUrl.lastPathComponent)_\(folderUrl.lastPathComponent)"
        let password = CalciVaultGlobalFunctions.shared.getPassword(userName: name)
        return password
    }
    
    func alertChanges(){
        switch mode {
        case .remove:
            passwordInterface()
            
        case .deleteFolder:
            passwordInterface()
            
        case .rename:
            self.dataTextField.text = textFieldPlaceholder
            
        case .newFolder:
            self.dataTextField.placeholder = textFieldPlaceholder
            
        case .folderPasswordOpen:
            passwordInterface()
            
        case .folderProtectedRename:
            passwordInterface()
            
        case .duplicate:
            passwordInterface()
            
        case .copyProtectedFolder:
            passwordInterface()
            
        case .moveProtectedFolder:
            passwordInterface()
            
        case .share:
            passwordInterface()
            
        case nil:
            break;
        }
        
    }    

    
    func passwordInterface(){
        self.dataTextField.placeholder = textFieldPlaceholder
        self.dataTextField.isSecureTextEntry = true
        self.eyeImageButton.setImage(eyeSlashImage, for: .normal)
        self.eyeImageButton.tintColor = .gray
    }
    
    func removePassword(folderUrl: Content){
        let name = "\(directoryUrl!.lastPathComponent)_\(folderUrl.path.lastPathComponent)"
        let oldPassword = CalciVaultGlobalFunctions.shared.getPassword(userName: name)
        if oldPassword == dataTextField.text{
            dismiss(animated: true)
                MBProgressHUD.showAdded(to: self.view, animated: true)
                CalciVaultGlobalFunctions.shared.deletePassword(username: name)
                self.warningLabel.isHidden = true
                MBProgressHUD.hide(for: self.view, animated: true)
            
            self.delegate?.showUpdateMessage(title: "Remove Password", message: "Your folder password removed successfully.")
            
        }
        else{
            self.warningLabel.isHidden = false
            doneButtonIsNotEnabled()
        }
    }
    
    
    func renameFolder(dirUrl: URL, folderUrl: Content, folderName: String){
        let fileManager = FileManager.default
        let directoryURL = dirUrl.appendingPathComponent(folderName)
        let folderExists = fileManager.fileExists(atPath: directoryURL.path)
        let oldName = "\(dirUrl.lastPathComponent)_\(folderUrl.path.lastPathComponent)"
        let newName = "\(dirUrl.lastPathComponent)_\(directoryURL.lastPathComponent)"
        if folderExists{
            self.warningLabel.isHidden = false
            doneButtonIsNotEnabled()
        }
        else{
            dismiss(animated: true){
                MBProgressHUD.showAdded(to: self.view, animated: true)
                self.warningLabel.isHidden = true
                self.delegate?.renamefolder(folderUrl: folderUrl, folderName: folderName, oldFolderName: oldName, name: newName)
            }
        }
    }
    
    func newfolder(dirUrl: URL, NewFolderName: String){
        let directoryURL = dirUrl.appendingPathComponent(NewFolderName)
        let folderExists = FileManager.default.fileExists(atPath: directoryURL.path)
        
        if folderExists{
            self.warningLabel.isHidden = false
            doneButtonIsNotEnabled()
        }
        else{
            dismiss(animated: true){
                self.warningLabel.isHidden = true
                self.delegate?.createNewFolder(NewFolderName: NewFolderName)
            }
        }
    }
    
    
    func checkFolderIsProtected(folderName: String, fldUrl: Content){
        let oldPassword = getPassword(directoryUrl: directoryUrl!, folderUrl: fldUrl.path)
        if oldPassword == dataTextField.text{
            dismiss(animated: true)
            self.delegate?.renameProtectedFolder(folderUrl: fldUrl)
        }
        else{
            self.warningLabel.isHidden = false
            doneButtonIsNotEnabled()
        }
    }
    
    
    func isCorrectPassword(folderContent: Content){
        let oldPassword = getPassword(directoryUrl: directoryUrl!, folderUrl: folderContent.path)
        if oldPassword == dataTextField.text{
            dismiss(animated: true)
            self.delegate?.isCorrectPasswordEnterDirectory(folderUrl: directoryContents!)
            
        }
        else{
            self.warningLabel.isHidden = false
            doneButtonIsNotEnabled()
        }
    }
    
    func deleteFolder(folderUrl: Content){
        let oldPassword = getPassword(directoryUrl: directoryUrl!, folderUrl: folderUrl.path)
        if oldPassword == dataTextField.text{
//            dismiss(animated: true){
                MBProgressHUD.showAdded(to: self.view, animated: true)
            if isMultipleSection{
                self.userDidCompleteAction(success: true)
            }
            else{
                dismiss(animated: true){
                    self.delegate?.deleteProtectedFolder(folderUrl: folderUrl)
                }
            }
//            }
            
        }
        else{
            self.warningLabel.isHidden = false
            doneButtonIsNotEnabled()
        }
    }
    
    func userDidCompleteAction(success: Bool) {
        completionHandler?(success)
        dismiss(animated: true, completion: nil)
    }
    
    func duplicateFolder(path: Content){
        let oldPassword = getPassword(directoryUrl: directoryUrl!, folderUrl: path.path)
        if oldPassword == dataTextField.text{
//            dismiss(animated: true){
                MBProgressHUD.showAdded(to: self.view, animated: true)
                if isMultipleSection{
                    self.userDidCompleteAction(success: true)
                }
                else{
                    dismiss(animated: true){
                        self.delegate?.protectedFolderDuplicate(path: path)
                    }
                }
//            }
            
        }
        else{
            self.warningLabel.isHidden = false
            doneButtonIsNotEnabled()
        }
    }
    
    
    func checkPasswordForCopy(path: Content){
        let password = getPassword(directoryUrl: directoryUrl!, folderUrl: path.path)
        if password == dataTextField.text{
//            dismiss(animated: true){
                MBProgressHUD.showAdded(to: self.view, animated: true)
            if isMultipleSection{
                self.userDidCompleteAction(success: true)
            }
            else{
                dismiss(animated: true){
                    self.delegate?.copyProtectedFolder(path: path)
                }
            }
//            }
            
        }
        else{
            self.warningLabel.isHidden = false
            doneButtonIsNotEnabled()
        }
    }
    
    func checkPasswordForMove(path: Content){
        let password = getPassword(directoryUrl: directoryUrl!, folderUrl: path.path)
        if password == dataTextField.text{
//            dismiss(animated: true){
                MBProgressHUD.showAdded(to: self.view, animated: true)
            if isMultipleSection{
                self.userDidCompleteAction(success: true)
            }
            else{
                dismiss(animated: true){
                    self.delegate?.moveProtectedFolder(path: path)
                }
            }
                
//            }
            
        }
        else{
            self.warningLabel.isHidden = false
            doneButtonIsNotEnabled()
        }
    }
    
    func sharePassword(path: Content){
        let password = getPassword(directoryUrl: directoryUrl!, folderUrl: path.path)
        if password == dataTextField.text{
//            dismiss(animated: true){
                MBProgressHUD.showAdded(to: self.view, animated: true)
            if isMultipleSection{
                self.userDidCompleteAction(success: true)
            }
            else{
                dismiss(animated: true){
                    self.delegate?.shareProtectedFolder(path: path)
                }
            }
//            }
            
        }
        else{
            self.warningLabel.isHidden = false
            doneButtonIsNotEnabled()
        }
    }
    
    //MARK: - IBAction Methods
    @IBAction func eyeButtonTapped(_ sender: UIButton){
        self.isEyeButtonToggle.toggle()
        if isEyeButtonToggle{
            self.dataTextField.isSecureTextEntry = false
            self.eyeImageButton.setImage(eyeImage, for: .normal)
        }
        else{
            self.dataTextField.isSecureTextEntry = true
            self.eyeImageButton.setImage(eyeSlashImage, for: .normal)
        }
    }
    
    @IBAction func cancelButtonTap(_ sender: UIButton){
//        dismiss(animated: true)
        userDidCompleteAction(success: false)
    }
    
    
    @IBAction func doneButtonTapped(_ sender: UIButton){
            switch mode {
            case .remove:
                removePassword(folderUrl: directoryContents!)
                
            case .rename:
                renameFolder(dirUrl: directoryUrl!, folderUrl: directoryContents!, folderName: dataTextField.text!)
                
            case .newFolder:
                newfolder(dirUrl: directoryUrl!, NewFolderName: dataTextField.text!)
                
            case .folderPasswordOpen:
                isCorrectPassword(folderContent: directoryContents!)
                
            case .folderProtectedRename:
                checkFolderIsProtected(folderName: dataTextField.text!, fldUrl: directoryContents!)
                
            case .deleteFolder:
                deleteFolder(folderUrl: directoryContents!)
                
            case .duplicate:
                duplicateFolder(path: directoryContents!)
                
            case .copyProtectedFolder:
                checkPasswordForCopy(path: directoryContents!)
                
            case  .moveProtectedFolder:
                checkPasswordForMove(path: directoryContents!)
                
            case .share:
                sharePassword(path: directoryContents!)
                
            case nil:
                print("mode is nil")
            }
        }
    
    
    @IBAction func forgotPasswordButtonTapped(_ sender: UIButton){
        dismiss(animated: true)
        self.delegate?.forgotPassword(path: directoryContents!)
        
    }
}


//MARK: - UiTextFieldDelegate Methods
extension CustomAlertViewController: UITextFieldDelegate{
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let newText = (dataTextField.text! as NSString).replacingCharacters(in: range, with: string)
        if newText.count < 1{
            doneButtonIsNotEnabled()
            self.warningLabel.isHidden = true
        }
        else{
            doneButtonIsEnabled()
            self.warningLabel.isHidden = true
        }
        return true
    }
}
