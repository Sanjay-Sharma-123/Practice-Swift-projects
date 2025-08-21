//
//  longPressPopOverTableViewCell.swift
//  Clone-Calculator
//
//  Created by Zencolor on 08/05/24.
//

import UIKit

class longPressPopOverTableViewCell: UITableViewCell {
    //MARK: - IBOutlet Declarations
    @IBOutlet var cellLabel: UILabel!
    @IBOutlet var cellImageView: UIImageView!
    
    
    //MARK: - Life Cycle Methods
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    //MARK: - User Defined Functions
    func configureLabel(button: btnNameImageName){
        let buttonName = button.btnType.rawValue
        self.cellLabel.text = buttonName
        
        if let image = UIImage(systemName: button.btnImageName.rawValue, withConfiguration: UIImage.SymbolConfiguration(scale: .small)){
            cellImageView.image = image
            if button.btnType.rawValue == "delete"{
                cellLabel.textColor = button.imageColor
                cellImageView.tintColor = button.imageColor
            }
        }
    }
}
