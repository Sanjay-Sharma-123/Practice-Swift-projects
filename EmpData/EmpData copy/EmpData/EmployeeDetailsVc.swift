//
//  DetailsViewController.swift
//  EmployeesData
//
//  Created by Zencolor on 08/01/24.
//

import UIKit

class EmployeeDetailsVc: UIViewController {

    @IBOutlet var employeeImage: UIImageView!
    @IBOutlet var firstNameDetails: UILabel!
    @IBOutlet var lastNameDetails: UILabel!
    @IBOutlet var agelbl: UILabel!
    @IBOutlet var addresslbl: UILabel!
   
    var empDetails: EmployeeDataModal?

    override func viewDidLoad() {
        super.viewDidLoad()
        firstNameDetails.text = empDetails?.fName
        lastNameDetails.text = empDetails?.lName
        agelbl.text = "\(empDetails?.age ?? 0)"
        addresslbl.text = empDetails?.address
        if  let imgName = empDetails?.imageName{
            let imagePAth = (GlobalData.shared.self.getImgPath()! as NSString).appendingPathComponent(imgName)
            
            if FileManager.default.fileExists(atPath: imagePAth){
                employeeImage.image = UIImage(contentsOfFile: imagePAth as String)
                
            }else{
                
                print("No Image")
            }
        }
    }
    

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // For Hide Navigation Bar
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // For Unhide Navigation Bar
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    //MARK: - User Action Methods
    // Edit Button Action
    @IBAction func editEmployeeDetails(_ sender: UIBarButtonItem) {
        // Create a view controller object to present programmatically.
        guard let detailsVC = self.storyboard?.instantiateViewController(withIdentifier: "employeeDetailsEdit") as? AddEmployeeDetailsVC else {
            return
        }
        detailsVC.mode = .update
        detailsVC.empDetails = self.empDetails
        
        self.navigationController?.pushViewController(detailsVC, animated: true)
        
    }
    
    // Back Button Action
    @IBAction func backEmployeeDetails(_ sender: UIBarButtonItem) {
        self.navigationController?.popViewController(animated: true)
    }
}
