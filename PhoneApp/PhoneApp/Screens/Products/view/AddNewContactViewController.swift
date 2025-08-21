//
//  AddNewContactViewController.swift
//  PhoneApp
//
//  Created by Zencolor on 05/03/24.
//



import UIKit

class AddNewContactViewController: UIViewController {

    //MARK: - Variable IBOutles Declaration
    @IBOutlet var imageView: UIImageView!
    @IBOutlet var firstName: UITextField!
    @IBOutlet var lastName: UITextField!
    @IBOutlet var phoneNumber: UITextField!
    @IBOutlet var favoriteIcon: UIButton!
    
    //MARK: - Variable Declaration 
    var receivePhoneNumber: String?
    var delegate: ContactUpdatedDelegate? = nil
    var isFavorite: Bool = false
    var imageSelectedByUser: Bool = false
    let imageName = UUID().uuidString
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        phoneNumber.text = receivePhoneNumber
        
    }
    
}


//MARK: - IBAction methods
extension AddNewContactViewController{
    // Updload an Image from user photo library
    @IBAction func addPhoto(_ sender: UIButton){
        let imagePicker = UIImagePickerController()
        imagePicker.allowsEditing = true
        imagePicker.delegate = self
        present(imagePicker, animated: true)
    }
    
    // Save contact Details
    @IBAction func addContactDetails(_ sender: UIBarButtonItem){
        guard let firstName = firstName.text, !firstName.isEmpty else{
            showAlert(message: "Enter your first name")
            return
        }
        
        guard let lastName = lastName.text, !lastName.isEmpty else{
            showAlert(message: "Enter your last name")
            return
        }
        
        guard let phoneNumber = phoneNumber.text, !phoneNumber.isEmpty else{
            showAlert(message: "Enter your phone number")
            return
        }
        
        if !imageSelectedByUser{
            showAlert(message: "Choose your profile image")
            return
        }
        
         
        let contact = ContactDataModel(
            firstName: firstName,
            lastName: lastName,
            phoneNumber: phoneNumber,
            isFavorite: isFavorite,
            imageName: imageName
        )
        let manager = DatabaseManager()
        saveImageToDocumentDirectory(imageName: imageName)
        manager.addContact(contact)
        delegate?.didAddNewContact()
        
        dismiss(animated: true)
    }
    
    // When user tap cancel button
    @IBAction func cancelAddContactPopOver(_ sender: UIBarButtonItem){
        dismiss(animated: true)
    }
    
    //When user click favorite icon
    @IBAction func favoriteIconTapped(_ sender: UIButton){
        isFavorite.toggle() // Toggle the favorite state
        updateFavoriteButton() // Update the button's appearance
    }
    
}


//MARK: - User Action Methods
extension AddNewContactViewController{
    
    //Show an alert when user empty any textfield
    func showAlert(message: String){
        let alertBox = UIAlertController(title: "Alert", message: message, preferredStyle: .alert)
        let okay = UIAlertAction(title: "Okay", style: .default)
        alertBox.addAction(okay)
        present(alertBox,  animated: true)
    }
    
    
    // Helper method to update the favorite icon button
    func updateFavoriteButton() {
        let imageName = isFavorite ? "favoriteIcon" : "Favorites"
        let image = UIImage(named: imageName)
        favoriteIcon.setImage(image, for: .normal)
    }
    
    func saveImageToDocumentDirectory(imageName: String){
        let fileUrl = URL.documentsDirectory.appending(component: imageName).appendingPathExtension("png")
        if let data = imageView.image?.pngData(){
            do{
                try data.write(to: fileUrl)
            }catch{
                print("Saving image to Document Directory error", error )
            }
        }
        
    }
}


// MARK: - Image Picker Delegate Methods
extension AddNewContactViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate{
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        guard let image = info[.editedImage] as? UIImage
        else {
            return
        }
        
        dismiss(animated: true)
        
        imageView.image = image
        imageSelectedByUser = true
    }

}


