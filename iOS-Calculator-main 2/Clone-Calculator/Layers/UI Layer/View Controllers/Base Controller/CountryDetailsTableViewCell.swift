//
//  CountryDetailsTableViewCell.swift
//  Clone-Calculator
//
//  Created by Zencolor on 22/08/24.
//

import UIKit

class CountryDetailsTableViewCell: UITableViewCell {

    //MARK: - IBOutlet Declarations
    @IBOutlet var countryDetailsStackView: UIStackView!
    @IBOutlet var countryImage: UIImageView!
    @IBOutlet var countryNameAndNameCode: UILabel!
    @IBOutlet var countryMobileCode: UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    //MARK: - User Defined Function
    func countryDetails(_ details: Country){
        if let emojiImage = imageFromEmoji(emoji: details.flag, size: 100) {
            countryImage.image = emojiImage
        }
        
        countryNameAndNameCode.text = "\(details.countryName) (\(details.code))"
        countryMobileCode.text = details.mobileCode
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
}
