//
//  PopOverVCTableViewCell.swift
//  Clone-Calculator
//
//  Created by Zencolor on 24/05/24.
//

import UIKit

class PopOverVCTableViewCell: UITableViewCell {

    //MARK: - IBOutlet Declarations
    @IBOutlet var buttonName: UILabel!
    @IBOutlet var premiumIconImageView: UIImageView!
    

    //MARK: - Life Cycle Methods
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
    
    //MARK: - User Defined Functions
    func fullFillSettingButtonNames(_ buttonName: String){
//        if buttons.isCheckMarked{
//            self.buttonName.text = buttons.buttonName.rawValue
//        }
//        else{
//            self.buttonName.text = buttons.buttonName.rawValue
//        }
//        return buttons.isCheckMarked
        self.buttonName.text = buttonName
    }
    
    
    func fullFillButtonNames(_ buttons: ActionButtons) -> Bool{
        if buttons.isCheckMarked{
            self.buttonName.text = buttons.buttonName.rawValue
        }
        else{
            self.buttonName.text = buttons.buttonName.rawValue
        }
        return buttons.isCheckMarked
    }
    
}
