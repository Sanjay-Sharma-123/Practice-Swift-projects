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
    
    @IBAction func saveBarButtonItemTapped(_ sender: UIBarButtonItem){
        
    }
    
    @IBAction func deleteButtonTapped(_sender: UIButton){
        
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
