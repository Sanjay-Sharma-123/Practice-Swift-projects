//
//  ViewController.swift
//  TODOManager
//
//  Created by Zencolor on 20/12/23.
//

import UIKit

var todolist: [ToDoItem] = []
var TODO_LIST_ITEMS: String = "TODO_LIST_ITEMS"
var TODOTableCell : String = "cell"
var Edit = ViewController()
var ChangeTextField: UITextField?

class ViewController: UIViewController {
    @IBOutlet var todobar : UITextField!
    @IBOutlet var addbutton : UIButton!
    @IBOutlet var table : UITableView!
    @IBOutlet var EditButton: UIBarButtonItem!
    
    //    var todolist: [ToDoItem] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.addbutton.layer.cornerRadius = 18
            //        navigationItem.rightBarButtonItem = editButtonItem
            //        self.navigationItem.rightBarButtonItem = self.editButtonItem
            
            //        Do any additional setup after loading the view.
            //        UserDefaults.standard.removeObject(forKey: TODOLISTITEMS)
            //        if let savedTodolist = UserDefaults.standard.value(forKey: TODOLISTITEMS) as? Array<ToDoItem>{
            //            todolist = savedTodolist
            //        }
            
            //        if let savedTodolist  = UserDefaults.standard.value(forKey: TODOLISTITEMS) as? Data,
            //           let todoItem = try? JSONDecoder().decode([ToDoItem].self, from: savedTodolist){
            //            todolist = todoItem
            //            }
            todolist = jsonDecoder(type: Array<ToDoItem>.self, key: TODO_LIST_ITEMS)
        emptyTextField(text: todobar.text)
            
        }
        
        
        
    }
    
    
    
    //MARK: - UITableView DataSource Method
    extension ViewController:  UITableViewDataSource{
        
        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            return todolist.count
        }
        
        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            let cell : UITableViewCell? = table.dequeueReusableCell(withIdentifier: TODOTableCell, for: indexPath)
            let todoItem = todolist[indexPath.row]
            
            cell?.textLabel?.text = todoItem.name
            
            //        cell?.detailTextLabel?.text = self.convertDateToString(date: todoItem.date)
            cell?.detailTextLabel?.text = self.convertDateToString(date: todoItem.date)
            
            return cell!
        }
        
        
        func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
            return .delete
        }
        
        func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
            return true
        }
        
        //        private func tableView(tableView: UITableView, canEditRowAtIndexPath indexPath: NSIndexPath) -> Bool {
        //            if(tableView.isEditing == true) {
        //                return false} else {
        //                    return true
        //                }
        //        }
        //
        
        func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
            return true
        }
        
        
        //          Including this function enables reordering
        func tableView(_ tableView: UITableView, moveRowAt sourceIndexPath: IndexPath,to destinationIndexPath: IndexPath)
        {
        let elem = todolist[sourceIndexPath.row]
        // let elem = todolist.remove(at: sourceIndexPath.row)
        todolist.remove(at: sourceIndexPath.row)
        todolist.insert(elem, at: destinationIndexPath.row)
        }
        
        
        
        // Including this function in the delegate enable left-swipe deleting
        func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath )
        {
        
        if (editingStyle == .delete) {
            tableView.beginUpdates()
            // Delete the Row From the Data Source
            todolist.remove(at: indexPath.row)
            // delete the row from the TableView
            tableView.deleteRows(at: [indexPath], with: .fade)
            tableView.endUpdates()
        }
        }
        
    }
    
    
    //MARK: - User Action Methods
    extension ViewController{
        
        // Add ToDo Items
        @IBAction func add(_ sender: UIButton) -> Void
        {
        guard let data = todobar.text
        else{
            return
        }
        
        let todoItem = ToDoItem(name: data)
       
        todolist.append(todoItem)
        //        UserDefaults.standard.set(todolist, forKey: TODOLISTITEMS)
        //        convert string to JSON data
        jsonEncoder(object: todolist, key: TODO_LIST_ITEMS)
        
        // After Adding Data in table reload
        table.reloadData()
        // After adding data todolist name clear
        todobar.text = ""
        
        }
        
        // Edit ToDo Items
        @IBAction func EditButtonPressed(_ sender: UIBarButtonItem) {
            //below condition when user press done bar button
            if table.isEditing == true {
                table.setEditing(false, animated: true)
                EditButton.title = "Edit"
                self.navigationItem.leftBarButtonItem =  nil
                jsonEncoder(object: todolist, key: TODO_LIST_ITEMS)
                todobar.isEnabled = true
                addbutton.isEnabled = true
            }
            //condition when user press edit button
            else{
                table.setEditing(true, animated: true)
                EditButton.title = "Done"
                self.addCancelButton()
                todobar.isEnabled = false
                addbutton.isEnabled = false
            }
            
        }
        
        // Cancel Button Actions
        func addCancelButton(){
            let cancelBarButton = UIBarButtonItem(title: "Cancel", style: .plain, target:self, action: #selector(cancelButtonPressed))
            self.navigationItem.leftBarButtonItem = cancelBarButton
        }
        
        @objc func cancelButtonPressed() {
            table.setEditing(false, animated: true)
            EditButton.title  = "Edit"
            self.navigationItem.leftBarButtonItem = nil
            todolist = jsonDecoder(type: Array<ToDoItem>.self, key: TODO_LIST_ITEMS)
            table.reloadData()
            todobar.isEnabled = true
            addbutton.isEnabled = true
        }
        
        func jsonDecoder<T: Decodable>(type: T.Type, key: String) -> T{
            if let savedTodolist  = UserDefaults.standard.value(forKey: key) as? String, let data = savedTodolist.data(using: .utf8)
            {
            do{
                let todoItems = try JSONDecoder().decode(type.self, from: data)
                return todoItems
            }catch{
                print(error)
            }
            
            }
            return [] as! T
        }
        
      
        func jsonEncoder(object: Any, key: String){
            
            if let encodableObject = object as? Encodable,  let JSONData = try? JSONEncoder().encode(encodableObject) {
                // convert JSON data to JSON string
                let JSONString: String? = String(data: JSONData, encoding: .utf8)!
                UserDefaults.standard.set(JSONString, forKey: key)
                print(JSONString!)
            }
        }
        
        // Convert Date to String
        func convertDateToString(date: Date) -> String{
            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .medium
            dateFormatter.timeStyle = .short
            //        let formattedDateString = dateFormatter.string(from:date)
            //        return formattedDateString
            return dateFormatter.string(from:date)
        }
        
        func emptyTextField(text: String? = ""){
            if text!.isEmpty {
                addbutton.isEnabled = false
            }
            else{
                addbutton.isEnabled = true
            }
        }

    }


//MARK: - UITextField Delegate Method
extension ViewController: UITextFieldDelegate{
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        let text = (textField.text! as NSString).replacingCharacters(in: range, with: string)
        
        emptyTextField(text: text)
        return true
    }
}
