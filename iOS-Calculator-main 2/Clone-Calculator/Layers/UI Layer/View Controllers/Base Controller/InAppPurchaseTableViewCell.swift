//
//  InAppPurchaseTableViewCell.swift
//  Clone-Calculator
//
//  Created by Zencolor on 10/07/24.
//

import UIKit

class InAppPurchaseTableViewCell: UITableViewCell {

    //MARK: - IBOutlet Declarations
    @IBOutlet var titleImage: UIImageView!
    @IBOutlet var title: UILabel!
    @IBOutlet var descrption: UILabel!
    
    
    
    //MARK: - Life Cycle Methods
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    //MARK: - User Defined Function
    func configureDetails(details: inAppPurchaseDescription){
        self.title.text = details.titleName.rawValue
        self.descrption.text = details.titleDescription.rawValue
        if let image = UIImage(systemName: details.titleImageName.rawValue, withConfiguration: UIImage.SymbolConfiguration(scale: .medium)){
            self.titleImage.image = image
        }
    }
}
