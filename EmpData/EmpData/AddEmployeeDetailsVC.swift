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
    
    var empDetails: EmployeeDataModal?{
        didSet{
            imgName = empDetails?.imageName
        }
    }
    var mode: Mode = .new
    var imgName: String? = nil
    var img: UIImage? = nil
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if mode == .update{
            self.navigationItem.title = "Update Details"
        }

        firstName.text = empDetails?.fName
        lastName.text = empDetails?.lName
        age.text = "\(empDetails?.age ?? 0)"
        address.text = empDetails?.address
        if  let empImageName = empDetails?.imageName{
            let imagePAth = GlobalData.shared.getImgPath()?.stringByAppendingPathComponent(path: empImageName)
            
            if FileManager.default.fileExists(atPath: imagePAth!){
                imageView.image = UIImage(contentsOfFile: imagePAth! as String)
                
            }else{
                
                print("No Image")
            }
        }
    }
    
}




    // MARK: -  User Action Methods
extension AddEmployeeDetailsVC{
  
    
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
        
        guard let fstName = firstName.text, let lasName = lastName.text, let ageString = age.text, !ageString.isEmpty, let address = address.text, !address.isEmpty, let imageName = imgName
        else{
            alertMessage()
            return
        }

        guard let age = Int(ageString) else{
            alertMessage(title: "Enter Proper Age", message: "Age should be in numbers")
            return
        }
        
        if mode == .new{
            self.empDetails = EmployeeDataModal(fName: fstName, lName: lasName, age: age, address: address, imageName: imageName)
            if let emp = empDetails{
                GlobalData.shared.employeeList.append(emp)
                GlobalData.shared.saveEmployeeDataIntoDatabase()
                let folderPath = (GlobalData.shared.getImgPath()?.stringByAppendingPathComponent(path: imgName!))!
                
                // Convert to Data
                if let image = img{
                    if let data = image.jpegData(compressionQuality: 0.8){
                        do {
                            try data.write(to: URL(filePath: folderPath))
                        } catch {
                            print("Unable to Write Image Data to Disk")
                        }
                    }
                }
            }
//            print(empDetails!)

            self.navigationController?.popViewController(animated: true)
        }
        else{
           
            self.empDetails?.fName = fstName
            self.empDetails?.lName = lasName
            self.empDetails?.age = age
            self.empDetails?.address = address
            self.empDetails?.imageName = imageName
            let index = GlobalData.shared.employeeList.firstIndex { employee in
                employee.id == self.empDetails?.id}
            let empImageName = GlobalData.shared.employeeList[index!].imageName
            if empImageName != imgName{
                let folderPath = (GlobalData.shared.getImgPath()?.stringByAppendingPathComponent(path: empImageName!))!
                do {
                    try FileManager.default.removeItem(at: URL(filePath: folderPath))
                    print("Successfully deleted file!")
                } catch {
                    print("Error deleting file: \(error)")
                }
                // Convert to Data
                if let image = img{
                    if let data = image.jpegData(compressionQuality: 0.8){
                        do {
                            try data.write(to: URL(filePath: folderPath))
                        } catch {
                            print("Unable to Write Image Data to Disk")
                        }
                    }
                }
            }
            if let emp = empDetails, let i = index{
                GlobalData.shared.employeeList[i] = emp
                GlobalData.shared.saveEmployeeDataIntoDatabase()
            }
           
            self.navigationController?.popToRootViewController(animated: true)
            
        }
    }
    
    }

    
// MARK: - Image Picker Delegate Methods
extension AddEmployeeDetailsVC : UIImagePickerControllerDelegate & UINavigationControllerDelegate {
    // Updload an Image from user photo library
    @IBAction func updloadEmpImage(_ sender: UIBarButtonItem){
        let picker = UIImagePickerController()
        picker.allowsEditing = true
        picker.delegate = self
        present(picker, animated: true)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        guard let image = info[.editedImage] as? UIImage, let fileUrl = info[UIImagePickerController.InfoKey.imageURL] as? URL
        else {
            return
        }
        
        dismiss(animated: true)
        img = image
        imageView.image = image
       imgName = fileUrl.lastPathComponent
        }
}
