//
//  ViewController.swift
//  EmployeesData
//
//  Created by Zencolor on 08/01/24.
//

import UIKit

class EmployeeListVC: UIViewController {
    var EmployeesData: String = "cell"
    @IBOutlet var AddButton: UIBarButtonItem!
    @IBOutlet var editButton: UIBarButtonItem!
    @IBOutlet var table: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.tintColor = .white
        self.navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        GlobalData.shared.employeeList = GlobalData.shared.loadEmployeeListFromDatabase()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        table.reloadData()
    }
   
}

//MARK: - User Action Methods
extension EmployeeListVC{
    @IBAction func editButtonPressed(_ sender: UIBarButtonItem) {
                //below condition when user press done bar button
                if table.isEditing == true {
                    table.setEditing(false, animated: true)
                    editButton.title = "Edit"
                    self.navigationItem.rightBarButtonItem = AddButton
                    GlobalData.shared.saveEmployeeDataIntoDatabase()
                }
                //condition when user press edit button
                else {
                    table.setEditing(true, animated: true)
                    editButton.title = "Done"
                    self.addCancelButton()
                }
        
    }
        func addCancelButton(){
            
            let cancelBarButton = UIBarButtonItem(title: "Cancel", style: .plain, target:self, action: #selector(cancelButtonPressed))
            cancelBarButton.tintColor = .white
            self.navigationItem.rightBarButtonItem = cancelBarButton
        }
    
        @objc func cancelButtonPressed() {
            table.setEditing(false, animated: true)
            editButton.title  = "Edit"
            self.navigationItem.leftBarButtonItem = editButton
            self.navigationItem.rightBarButtonItem = AddButton
            GlobalData.shared.employeeList = GlobalData.shared.loadEmployeeListFromDatabase()
            table.reloadData()
            
        }
    
}

//MARK: - UITableView Delegate Method
extension EmployeeListVC: UITableViewDelegate{
    // When user select a row
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // Create a view controller object to present programmatically.
        guard let detailsVC = self.storyboard?.instantiateViewController(withIdentifier: "DetailsVC") as? EmployeeDetailsVc else{
            return
        }

        detailsVC.empDetails = GlobalData.shared.employeeList[indexPath.row]
        self.navigationController?.pushViewController(detailsVC, animated: true)
        
    }
    
}



//MARK: - UITableView DataSource Methods
extension EmployeeListVC: UITableViewDataSource{
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return GlobalData.shared.employeeList.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: UITableViewCell? = table.dequeueReusableCell(withIdentifier: EmployeesData, for: indexPath)
        let empDetails = GlobalData.shared.employeeList[indexPath.row]
      
        if  let imgName = empDetails.imageName{
//            let imagePAth = (GlobalData.shared.self.getImgPath()! as NSString).appendingPathComponent(imgName)
            let imagePAth = GlobalData.shared.self.getImgPath()?.stringByAppendingPathComponent(path: imgName)
            
            if FileManager.default.fileExists(atPath: imagePAth!){
                cell?.imageView?.image = UIImage(contentsOfFile: imagePAth! as String)
                
            }else{
                
                print("No Image table cell")
            }
        }
        cell?.textLabel?.text = "\(empDetails.fName) \(empDetails.lName)"
        cell?.accessoryType = UITableViewCell.AccessoryType.disclosureIndicator
        return cell!
    }
    
    
    func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        return .delete
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        return true
    }

    
    // Including this function enables reordering
    func tableView(_ tableView: UITableView, moveRowAt sourceIndexPath: IndexPath,to destinationIndexPath: IndexPath)
    {
    let elem = GlobalData.shared.employeeList[sourceIndexPath.row]
    
    GlobalData.shared.employeeList.remove(at: sourceIndexPath.row)
    GlobalData.shared.employeeList.insert(elem, at: destinationIndexPath.row)
    }
    
    
    
    // Including this function in the delegate enable left-swipe deleting
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath )
    {
    
        if (editingStyle == .delete) {
            tableView.beginUpdates()
            // Delete the Row From the Data Source
            GlobalData.shared.employeeList.remove(at: indexPath.row)
            // delete the row from the TableView
            tableView.deleteRows(at: [indexPath], with: .fade)
            tableView.endUpdates()
        }
    }
    
}
