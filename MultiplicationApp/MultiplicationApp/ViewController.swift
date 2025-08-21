import UIKit

class DownloadViewController: UIViewController {
    
    @IBOutlet var label: UILabel!
    @IBOutlet var mylabel: NSLayoutConstraint!
    
    var timer: Timer?
    var progress: Float = 0.0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        mylabel.constant = 5
        }
        
    
    
   
}

extension UIColor {
    static func rgba(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1.0) -> UIColor {
        return UIColor(red: red / 255, green: green / 255, blue: blue / 255, alpha: alpha)
    }
}
