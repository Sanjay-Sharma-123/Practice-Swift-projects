//
//  ContactsViewController.swift
//  PhoneApp
//
//  Created by Zencolor on 04/03/24.
//

import UIKit

class ContactsViewController: UIViewController {

    //MARK: - IBOutlet Declarations
    
    @IBOutlet var searchContactName: UISearchBar!
    @IBOutlet var contactTableView: UITableView!
    @IBOutlet var editBarButton: UIBarButtonItem!
    @IBOutlet var addBarButton: UIBarButtonItem!
    
    //MARK: - Variable Declarations
    
    var contacts: [ContactEntity] =  []
    var searchedContacts: [ContactEntity] = [] //Array to hold searched contacts
    var contactsTableCellIdentifire: String = "cell"
    let manager = DatabaseManager()
    
    
    //MARK: - ContactsViewController Life Cycle Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        searchContactName.delegate = self // Set the delegate for the search bar
        contactTableView.dataSource = self // Set the data source for the contectTableView
        contactTableView.delegate = self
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
            searchContactName.isUserInteractionEnabled = true
        }
        // When user click on Edit button
        else{
            contactTableView.setEditing(true, animated: true)
            // Disable user interaction when table is in editing mode
            searchContactName.isUserInteractionEnabled = false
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
        contacts = manager.fetchContacts()
        searchedContacts = contacts
        //For reload contactTableView Data
        contactTableView.reloadData()
    }
    
    @objc func doneBarButtonItemTapped(){
        contactTableView.setEditing(false, animated: true)
        self.navigationItem.leftBarButtonItem = editBarButton
        self.navigationItem.rightBarButtonItem = addBarButton
        // Enable user interaction on search bar when user click on done bar button item
        searchContactName.isUserInteractionEnabled = true
        manager.deleteContact(contacts: contacts)
        getContacts() // Reload contacts after deletion
    }
    
    @objc func cancelBarButtonItemTapped(){
        contactTableView.setEditing(false, animated: true)
        self.navigationItem.leftBarButtonItem = editBarButton
        self.navigationItem.rightBarButtonItem = addBarButton
        getContacts()
        //Enable user interacton on search bar when user click on cancel bar button item
        searchContactName.isUserInteractionEnabled = true
    }
}


//MARK: - UITableViewDataSource Methods

extension ContactsViewController: UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        searchedContacts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = contactTableView.dequeueReusableCell(withIdentifier: contactsTableCellIdentifire)else{
            return UITableViewCell()
        }
        let contacts = searchedContacts[indexPath.row]
        var content =  cell.defaultContentConfiguration()
        content.text = "\(contacts.firstName ?? "") \(contacts.lastName ?? "")"
        let imageURL = URL.documentsDirectory.appending(component: contacts.imageName ?? "").appendingPathExtension("png")
        content.image = UIImage(contentsOfFile: imageURL.path)
        
        var setImageSize = content.imageProperties
        setImageSize.maximumSize = CGSize(width: 50, height: 50)
        content.imageProperties  = setImageSize
        cell.contentConfiguration = content //MIMP

        return cell
    }
    
    // This method is called when the user commits a specific editing action on a row of a UITableView, such as deletion, insertion, or other custom actions.
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if(editingStyle == .delete){
            contactTableView.beginUpdates()
            let deletedContact = contacts.remove(at: indexPath.row)
            if let index = searchedContacts.firstIndex(of: deletedContact) {
                searchedContacts.remove(at: index)
            }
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
        updateContactVC.contactDetails = contacts[indexPath.row]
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
        
    }
    
    
}


//MARK: - UISearchBarDelegate Methods

extension ContactsViewController: UISearchBarDelegate {
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            // If search text is empty, display all contacts
            searchedContacts = contacts
        } else {
            // Filter contacts based on search text
            searchedContacts = contacts.filter { contact in
                // You can customize the search criteria here
                return (contact.firstName?.contains(searchText) ?? false) ||
                (contact.lastName?.contains(searchText) ?? false)
            }
        }
        
        // Reload table view to display filtered results
        contactTableView.reloadData()
    }
}
