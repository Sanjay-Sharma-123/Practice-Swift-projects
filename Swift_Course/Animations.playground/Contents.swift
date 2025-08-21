//: A UIKit based Playground for presenting user interface

import UIKit
import PlaygroundSupport

class ViewController: UIViewController {
    
    static let name = "Sanjay Sharma"
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    }
// Present the view controller in the Live View window
PlaygroundPage.current.liveView = ViewController()
