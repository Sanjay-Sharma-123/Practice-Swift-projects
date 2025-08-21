//
//  ViewController.swift
//  FirstIOSApp
//
//  Created by Zencolor on 21/12/23.
//

import UIKit

class ViewController: UIViewController {
    
    @IBOutlet var label1: UILabel?
    @IBOutlet var label2: UILabel?
    @IBOutlet var label3: UILabel?
    @IBOutlet var textfield1: UITextField?
    @IBOutlet var textfield2: UITextField?
    @IBOutlet var button: UIButton?
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }
    @IBAction func sum() -> Void
    {
        var x : Int
        var y : Int
        var z : Int
//        if let value1 = textfield1?.text, let value2 = textfield2?.text{
//            x = Int (value1)!
//             y = Int (value2)!
//             z = x + y
//             label3?.text = "Result = \(z)"
//
//        }
       
//        x = Int(textfield1!.text!)!
//        y = Int(textfield2!.text!)!
//        z = x + y
//        label3?.text = "Result is \(z)"
        if let num1 = textfield1?.text, let num2 = textfield2?.text{
            x = Int(num1)!
            y = Int(num2)!
            z = x + y
            label3!.text = "\(x) + \(y) = \(z)"
        }
    }

}

