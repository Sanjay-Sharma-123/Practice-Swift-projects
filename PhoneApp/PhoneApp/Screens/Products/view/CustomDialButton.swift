

import Foundation
import UIKit

 @IBDesignable class CustomDialButton: UIButton{
    
     //MARK: -  CustomDialButton Instance Methods
    override func awakeFromNib() {
        super.awakeFromNib()
        
       setupView()
    }
     override func prepareForInterfaceBuilder() {
         setupView()
     }
     override func layoutSubviews() {
         super.layoutSubviews()
         self.frame.size.width = 70
         self.frame.size.height = 70
     }
     
     func setupView() {
         self.layer.cornerRadius = cornerRadius
         self.backgroundColor = buttonBackgroundColor
         self.tintColor = buttonTintColor
     }
     @IBInspectable var buttonTintColor: UIColor = .black {
         didSet {
             self.tintColor = buttonTintColor
         }
     }
     
     @IBInspectable var cornerRadius: CGFloat = 35{
         didSet{
             self.layer.cornerRadius  = cornerRadius
         }
     }
     
     @IBInspectable var buttonBackgroundColor: UIColor = .tertiarySystemFill{
         didSet{
             self.backgroundColor = buttonBackgroundColor
         }
     }
}
