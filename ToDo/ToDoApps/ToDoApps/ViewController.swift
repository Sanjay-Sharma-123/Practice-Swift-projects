//
//  ViewController.swift
//  ToDoApps
//
//  Created by Zencolor on 21/12/23.
//

import UIKit

class ViewController: UIViewController {
    
    var todoNames:[String] = [ "Sanjay Sharma", "Ajay", "Anish","Vijay", "Rahul"]
    @IBOutlet var mydata: UITextField!
    @IBOutlet var mytable: UITableView!
//    @IBOutlet var button : UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }


    @IBAction func AddData(_ sender: Any) {
        guard let data = mydata.text
        else
        {
            return
        }
        todoNames.append(data)
        let alertTitle = "Savind Data"
        let alertMessage = "Data has been added in TableView successfully"
        let alertBox = UIAlertController(title: alertTitle, message: alertMessage, preferredStyle: .alert)
        let alertAction = UIAlertAction(title: "OK", style: .default, handler: nil)
        alertBox.addAction(alertAction)
        present(alertBox,animated: true)
        mytable.reloadData()
        mydata.text = ""
    }
}
extension ViewController : UITableViewDataSource, UITableViewDelegate
{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return todoNames.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell : UITableViewCell? = mytable.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell?.textLabel?.text = todoNames[indexPath.row]
        return cell!
    }
    
    
}
