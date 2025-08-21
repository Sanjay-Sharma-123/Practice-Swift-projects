//
//  UpdateContactDetailsViewController.swift
//  PhoneApp
//
//  Created by Zencolor on 10/03/24.
//

import UIKit

class UpdateContactDetailsViewController: UIViewController {

    //MARK: - Variable IBOutles Declaration
    @IBOutlet var imageView: UIImageView!
    @IBOutlet var firstName: UITextField!
    @IBOutlet var lastName: UITextField!
    @IBOutlet var phoneNumber: UITextField!
    @IBOutlet var favoriteIcon: UIButton!
    @IBOutlet var favoriteLabel: UILabel!
    
    
    
    //MARK: - Variable Declaration
    var contactDetails: ContactEntity? = nil
    var isFavorite: Bool?
    var imageName = UUID().uuidString
    var delegate: ContactUpdatedDelegate?
    let manager = DatabaseManager()
    
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.isNavigationBarHidden = true
        firstName.text = contactDetails?.firstName
        lastName.text = contactDetails?.lastName
        phoneNumber.text = contactDetails?.phoneNumber
        isFavorite = contactDetails?.isFavorite
        updateFavoriteButton()
        imageName = (contactDetails?.imageName)!
        let imageURL = URL.documentsDirectory.appending(component: imageName).appendingPathExtension("png")
        imageView.image = UIImage(contentsOfFile: imageURL.path)
    }
    
}


//MARK: - IBAction Methods
extension UpdateContactDetailsViewController{
    @IBAction func cancelBarButtonItemTapped(_ sender: UIBarButtonItem){
        dismiss(animated: true)
    }
    
    @IBAction func updateBarButtonItemTapped(_ sender: UIBarButtonItem){

        let updatedContactData = ContactDataModel(
            firstName: firstName.text!,
            lastName: lastName.text!,
            phoneNumber: phoneNumber.text!,
            isFavorite: isFavorite!,
            imageName: (contactDetails?.imageName)!
        )
        
        saveImageToDocumentDirectory(imageName: updatedContactData.imageName)
        manager.updateContact(contact: updatedContactData, contactEntity: contactDetails!)
        delegate?.didUpdateContact()
        dismiss(animated: true)
    }
    
    @IBAction func deleteButtonTapped(_sender: UIButton){
        manager.deleteUpdateuser(contact: contactDetails!)
        delegate?.didUpdateContact()
        dismiss(animated: true)
        
    }
    
    @IBAction func updateImage(_ sender: UIButton){
        let imagePicker = UIImagePickerController()
        imagePicker.allowsEditing = true
        imagePicker.delegate = self
        present(imagePicker, animated: true)
    }
    
    //When user click favorite icon
    @IBAction func favoriteIconTapped(_ sender: UIButton){
        isFavorite?.toggle() // Toggle the favorite state
        updateFavoriteButton() // Update the button's appearance
    }
}


//MARK: - User Defined  Functions
extension UpdateContactDetailsViewController{
    // Helper method to update the favorite icon button
    func updateFavoriteButton() {
        let imageName = isFavorite! ? "favoriteIcon" : "Favorites"
        let image = UIImage(named: imageName)
        favoriteIcon.setImage(image, for: .normal)
    }
    
    // Save image to document directory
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
extension UpdateContactDetailsViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate{
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        guard let image = info[.editedImage] as? UIImage
        else {
            return
        }
        
        dismiss(animated: true)
        
        imageView.image = image
        
    }
    
}
