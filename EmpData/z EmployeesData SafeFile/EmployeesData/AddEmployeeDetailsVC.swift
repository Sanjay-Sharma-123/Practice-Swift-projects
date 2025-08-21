//
//  AddEmployeeViewController.swift
//  EmployeesData
//
//  Created by Zencolor on 08/01/24.
//

import UIKit

enum Mode: String {
case new, update
}

class AddEmployeeDetailsVC: UIViewController {
    
    
    @IBOutlet var imageView: UIImageView!
    @IBOutlet var firstName: UITextField!
    @IBOutlet var lastName: UITextField!
    @IBOutlet var age: UITextField!
    @IBOutlet var address: UITextView!
    var empDetails: EmployeeDataModal?
    var mode: Mode = .new
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if mode == .update{
            self.navigationItem.title = "Update Details"
        }

        firstName.text = empDetails?.fName
        lastName.text = empDetails?.lName
        age.text = "\(empDetails?.age ?? 0)"
        address.text = empDetails?.address
    }
    
}

    // MARK: -  User Action Methods
extension AddEmployeeDetailsVC{
    // Updload an Image
    @IBAction func updloadEmpImage(_ sender: UIBarButtonItem){
        
    }
    
    // Alert Message
    func alertMessage(title: String = "Fill all Fields", message: String = "All Fields are mendatory. Please fill all fields."){
        //Create alert title
        let alertTitle = title
        // Create alert message
        let message = message
        // Create alertBox
        let alertBox = UIAlertController(title: alertTitle, message: message, preferredStyle: .alert)
        // Create alertAction
        let alertAction = UIAlertAction(title: "OK", style: .default, handler: nil)
        // Add alertAction in alertBox
        alertBox.addAction(alertAction)
        // Display on screen
        present(alertBox, animated: true, completion: nil)
    }
    
    // Save Employee details through save button
    @IBAction func saveEmployeeDetails(_ sender: UIBarButtonItem) {
        
        guard let fstName = firstName.text, let lasName = lastName.text, let ageString = age.text, !ageString.isEmpty, let address = address.text, !address.isEmpty
        else{
            alertMessage()
            return
        }
        guard let age = Int(ageString) else{
            alertMessage(title: "Enter Proper Age", message: "Age should be in numbers")
            return
        }
        
        if mode == .new{
            self.empDetails = EmployeeDataModal(fName: fstName, lName: lasName, age: age, address: address)
            if let emp = empDetails{
                GlobalData.shared.employeeList.append(emp)
                GlobalData.shared.saveEmployeeDataIntoDatabase()
            }
            

            self.navigationController?.popViewController(animated: true)
        }
        else{
           
            self.empDetails?.fName = fstName
            self.empDetails?.lName = lasName
            self.empDetails?.age = age
            self.empDetails?.address = address
            let index = GlobalData.shared.employeeList.firstIndex { employee in
                employee.id == self.empDetails?.id
            }
            if let emp = empDetails, let i = index{
                GlobalData.shared.employeeList[i] = emp
                GlobalData.shared.saveEmployeeDataIntoDatabase()
            }
           
            self.navigationController?.popToRootViewController(animated: true)
            
        }
}
    
    }

    
