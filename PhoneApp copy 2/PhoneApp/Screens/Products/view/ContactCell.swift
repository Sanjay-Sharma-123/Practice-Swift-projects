//
//  ContactCell.swift
//  PhoneApp
//
//  Created by Zencolor on 12/03/24.
//

import UIKit

class ContactCell: UITableViewCell {

    //MARK: - IBOutlet Declarations
    @IBOutlet var contactProfileImageView: UIImageView!
    @IBOutlet var contactFullName: UILabel!
    
    //MARK: - Variable Declaration
    var  contacts: ContactEntity?  {
        // Jaise hi contact ko value milegi tab did set call hoda aur willset value milane ke pahale call hota hai
        didSet{// Property Observer
             contactConfiguration()
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        contactProfileImageView.layer.cornerRadius = contactProfileImageView.frame.size.height / 2
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}

//MARK: - User Action Methods
extension ContactCell{
    func contactConfiguration(){
        guard let contacts else{ return }
         
        contactFullName.text = "\(contacts.firstName ?? "") \(contacts.lastName ?? "")"
        
        let imageURL = URL.documentsDirectory.appending(component: contacts.imageName ?? "").appendingPathExtension("png")
        contactProfileImageView.image = UIImage(contentsOfFile: imageURL.path)
    }
}
