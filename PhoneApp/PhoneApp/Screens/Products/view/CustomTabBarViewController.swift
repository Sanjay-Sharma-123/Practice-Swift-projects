import UIKit

class CustomTabBarController : UITabBarController{
    
    //MARK: - CustomTabBarController Variable Diclarations
    @IBInspectable var intialIndex: Int = 0
    
    
    //MARK: - CustomTabBarController Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        selectedIndex = intialIndex
        tabBarController?.tabBar.isHidden = true
    }
    }
