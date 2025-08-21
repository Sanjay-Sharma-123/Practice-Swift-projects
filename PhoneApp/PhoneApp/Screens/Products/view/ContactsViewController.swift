//
//  ContactsViewController.swift
//  PhoneApp
//
//  Created by Zencolor on 04/03/24.
//

import UIKit
import CoreData

class ContactsViewController: UIViewController {

    //MARK: - IBOutlet Declarations
    
    @IBOutlet var searchContactName: UISearchBar!
    @IBOutlet var contactTableView: UITableView!
    @IBOutlet var editBarButton: UIBarButtonItem!
    @IBOutlet var addBarButton: UIBarButtonItem!
    
    //MARK: - Variable Declarations
    
    var contacts: [ContactEntity] =  []
    var deletedContacts: [ContactEntity] = []
    let manager = DatabaseManager()
    let CONTACT_CELL_REUSE_IDENTIFIER = "ContactCell"
    var contactDict: [(key: String, value: Array<ContactEntity>)] = []
     
    
    //MARK: - ContactsViewController Life Cycle Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        searchContactName.delegate = self // Set the delegate for the search bar
        contactTableView.dataSource = self // Set the data source for the contectTableView
        contactTableView.delegate = self
        contactTableView.register(UINib(nibName: "ContactCell", bundle: nil), forCellReuseIdentifier: CONTACT_CELL_REUSE_IDENTIFIER)
    }
  
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        getContacts()
    }
    
}


//MARK: - IBAction Methods
extension ContactsViewController{
    @IBAction func addNewContact(_ sender: UIButton){
        guard let addNewContactVC =  self.storyboard?.instantiateViewController(withIdentifier: "PopOverAddNewContactVC") as? AddNewContactViewController else{
            return
        } 
        addNewContactVC.delegate = self
        let navigationController = UINavigationController(rootViewController: addNewContactVC)
        
        // Set the presentation style
        navigationController.modalPresentationStyle = .popover
        
        // Present the popover
        present(navigationController, animated: true, completion: nil)
    }
      
    
    @IBAction func editContacts(_ sender: UIBarButtonItem){
        // When user click on Done button
        if(contactTableView.isEditing == true){
            
            contactTableView.setEditing(false, animated: true)
        }
        // When user click on Edit button
        else{
            contactTableView.setEditing(true, animated: true)
            // Disable user interaction when table is in editing mode
            self.navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(doneBarButtonItemTapped))
            self.navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(cancelBarButtonItemTapped))
        }
    }
}

//MARK: - User action Methods
extension ContactsViewController{
    
    //Get contacts and reload contact table view
    func getContacts(){
        
        //Insert ContactEntity array data in contacts
//        contacts = manager.fetchContacts()
        contactDict = manager.sectionTitleAndTitleArray()
        //For reload contactTableView Data
        contactTableView.reloadData()
        // Sort dictionary by keys (section titles)
        
    }

    
    @objc func doneBarButtonItemTapped(){
        contactTableView.setEditing(false, animated: true)
        self.navigationItem.leftBarButtonItem = editBarButton
        self.navigationItem.rightBarButtonItem = addBarButton
        manager.deleteContact(contacts: deletedContacts)
        getContacts() // Reload contacts after deletion
        deletedContacts  = []
    }
    
    @objc func cancelBarButtonItemTapped(){
        contactTableView.setEditing(false, animated: true)
        self.navigationItem.leftBarButtonItem = editBarButton
        self.navigationItem.rightBarButtonItem = addBarButton
        getContacts()
        deletedContacts = []
    }
}


//MARK: - UITableViewDataSource Methods

extension ContactsViewController: UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return contactDict[section].value.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = contactTableView.dequeueReusableCell(withIdentifier: CONTACT_CELL_REUSE_IDENTIFIER, for: indexPath) as? ContactCell else{
            return UITableViewCell()
        }
        let contact = contactDict[indexPath.section].value[indexPath.row]
        cell.contacts = contact
        return cell
        
    }
    
    // How much number of sectoins in tableview a,b,c....z
    func numberOfSections(in tableView: UITableView) -> Int {
        return contactDict.count
    }
    
    // Display index in right side of tableView from a to z who available in contactDict of keys
    func sectionIndexTitles(for tableView: UITableView) -> [String]? {
        return contactDict.map{$0.key}
    }
    
    // each sectoin ke header hai usake andar a,b,c display karawane ke liye
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        guard section < contactDict.count else {
            return nil
        }
        return contactDict[section].key
    }
    
    // This method is called when the user commits a specific editing action on a row of a UITableView, such as deletion, insertion, or other custom actions.
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            contactTableView.beginUpdates()
            guard indexPath.section < contactDict.count else {
                return
            }
            
//            var section = contactDict[indexPath.section].value
//            deletedContacts.append(section.remove(at: indexPath.row))
            
            deletedContacts.append(contactDict[indexPath.section].value.remove(at: indexPath.row))
            contactTableView.deleteRows(at: [indexPath], with: .fade)
            contactTableView.endUpdates()
        }
    }
}


//MARK: - UITableViewDelegate methods
extension ContactsViewController: UITableViewDelegate{
   // Asks the data source to verify that given row is editable. It allows to control whether a particular row in a UITableView can be edited. if true the user edit and flase then don't edit
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    // Asks the delegate for the editing style of a row at a particular location in a table view. It allows to specify the editing style for a particular row in a UITableView when the table view is in editing mode. This function is called when the user tries to edit a row, such as by swiping left or right on the row. And assign more UITableViewCell.EditingStyle like .delete(minus sign red circle for delete a row), .insert(plus green circle for update a row) and .none(No editing controll)
    func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        return .delete
    }
    
    
    // When user select a row
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let updateContactVC = self.storyboard?.instantiateViewController(withIdentifier: "updateContactDetails") as? UpdateContactDetailsViewController else{return}
        updateContactVC.delegate = self
        guard indexPath.section < contactDict.count else {
            return
        }
        
        let section = contactDict[indexPath.section].value
        
        guard indexPath.row < section.count else {
            return
        }
        
        updateContactVC.contactDetails = section[indexPath.row]
        let navigationController = UINavigationController(rootViewController: updateContactVC)
        
        // Set the presentation style
        navigationController.modalPresentationStyle = .popover
        
        // Present the popover
        present(navigationController, animated: true, completion: nil)

    }
}


//MARK: - ContactUpdateDelegate Methods
extension ContactsViewController: ContactUpdatedDelegate{
    func didAddNewContact() {
        getContacts()
    }
    
    func didUpdateContact() {
        getContacts()
    }
    
    
}


//MARK: - UISearchBarDelegate Methods

extension ContactsViewController: UISearchBarDelegate {
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.count > 0{
           contactDict = manager.searchContacts(text: searchText)
        }
        else{
            contactDict = manager.sectionTitleAndTitleArray()
        }
        contactTableView.reloadData()
    }
    
    // When search text in search bar then call searchBarTextDidBeginEditing function
    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        // Show cancel button right side of the search bar
        searchBar.showsCancelButton  = true
    }
    
    // When user click on cancel bar button 
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        // Remove cancel button
        searchBar.showsCancelButton = false
        // Empty search bar
        searchBar.text = ""
        // Dismiss the keyboard
        searchBar.resignFirstResponder()
        // Fetch contats to database
        getContacts()
        // Reload contactTableView
        contactTableView.reloadData()
    }
}
