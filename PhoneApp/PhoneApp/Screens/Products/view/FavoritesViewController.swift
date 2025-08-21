//
//  ViewController.swift
//  PhoneApp
//
//  Created by Zencolor on 29/02/24.
//

import UIKit

class FavoritesViewController: UIViewController {
    

    //MARK: - IBOutlet Declarations
    @IBOutlet var favoriteContactsTableView: UITableView!
    @IBOutlet var editBarButton: UIBarButtonItem!
    @IBOutlet var addBarButton: UIBarButtonItem!
    
     
    //MARK: - Variable  Declartoins
    var favoriteContacts: [(key: String, value: Array<ContactEntity>)] = []
    var removedFavoriteContacts: [ContactEntity] = []
    let CONTACT_CELL_REUSE_IDENTIFIER = "ContactCell"
    let manager = DatabaseManager()
    
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        favoriteContactsTableView.dataSource = self
        favoriteContactsTableView.delegate = self
        favoriteContactsTableView.register(UINib(nibName: "ContactCell", bundle: nil), forCellReuseIdentifier: CONTACT_CELL_REUSE_IDENTIFIER)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        getFavoriteContacts()
    }

}


//MARK: - IBAction Methods
extension  FavoritesViewController{
    @IBAction func addContactToFavoriteContact(_ sender: UIBarButtonItem){
        // Present AddNewContactViewController from the favoritesViewCotroller
        guard let addNewContactVC =  self.storyboard?.instantiateViewController(withIdentifier: "selectFavoriteContact") as? AddCotactsToFavoriteContacts else{
            return
        }
        addNewContactVC.delegate = self
        // Create root navigation controller for AddNewContactViewController
        let navigationController = UINavigationController(rootViewController: addNewContactVC)
        navigationController.navigationBar.isHidden  = true
        // Set the presentation style
        navigationController.modalPresentationStyle = .popover
        
        // Present the popover on the favoritesViewController
        present(navigationController, animated: true, completion: nil)
    }
    
    // When user click on edit button
    @IBAction func editFavoriteContacts(_ sender: UIBarButtonItem){
        // When user click on Done button
        if(favoriteContactsTableView.isEditing == true){
            // Disable table editing mode
            favoriteContactsTableView.setEditing(false, animated: true)
        }
        else{
            // Enable table editing mode
            favoriteContactsTableView.setEditing(true, animated: true)
            // Show cancel bar button item on left bar button item in navigation bar item when user click on edit button bar item
            self.navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(cancelBarButtonPressed))
            // Show Done bar button item on right bar button item in navigation bar button item When user click on Edit button
            self.navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(doneBarButtonPressed))
        }
    }
}


//MARK: - User Action Methods
extension FavoritesViewController{
    // Fetch contact list data from database and reload data of favorite contact table
    func getFavoriteContacts(){
        //Insert ContactEntity array data in contacts
        favoriteContacts = manager.fetchFavoriteContacts()
        // Reload contact table Data
        favoriteContactsTableView.reloadData()
    }
 
    @objc func cancelBarButtonItemOfPopOver(){
        dismiss(animated: true)
    }
    
    //When user click on cancel bar button item
    @objc func cancelBarButtonPressed() {
        // Disable table editing mode
        favoriteContactsTableView.setEditing(false, animated: true)
        // Show edit bar button item on right bar button item in navigation bar item
        self.navigationItem.rightBarButtonItem = editBarButton
        // Show add bar button item on right bar button item in navigation bar item
        self.navigationItem.leftBarButtonItem =  addBarButton
        // Fetch contact list data from database and reload data of favorite contact table
        getFavoriteContacts()
        removedFavoriteContacts = []
    }
    
    //When user click on done bar button item
    @objc func doneBarButtonPressed(){
        // Disable table editing mode
        favoriteContactsTableView.setEditing(false, animated: true)
        // Show edit bar button item in right bar button item in navigaton bar item
        self.navigationItem.rightBarButtonItem = editBarButton
        // Show add bar button item in right bar button item in navigation bar item
        self.navigationItem.leftBarButtonItem =  addBarButton
        manager.removeFavoriteContacts(favoriteContacts: removedFavoriteContacts)
        getFavoriteContacts()
        removedFavoriteContacts = []
    }
}


//MARK: - UITAbleViewDataSource Methods
extension FavoritesViewController: UITableViewDataSource{
    // Tells the data source to return the number of rows in a given section of favoriteContactTableView
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // Count indes numbers in favoriteContact Array
        favoriteContacts[section].value.count
    }
    
    // Asks the data source for a cell to insert in a particular location of the favoriteContactTableView / Insert data in cell of favoriteContactTableView
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // To make reusable cell for reducing memory consumption and improve scrolling performance
        guard let cell = favoriteContactsTableView.dequeueReusableCell(withIdentifier: CONTACT_CELL_REUSE_IDENTIFIER) as? ContactCell else{
            return UITableViewCell()
        }
        // To give values from indexPath of favoriteContacts array to favoriteContact property
        let favoriteContact  =  favoriteContacts[indexPath.section].value[indexPath.row]
        // If removedFavoriteContacts contain favorite contact then .checkmark otherwise .none
        
        cell.contacts = favoriteContact
        return cell
        
    }
    
    // How much number of sectoins in tableview a,b,c....z
    func numberOfSections(in tableView: UITableView) -> Int {
        return favoriteContacts.count
    }
    
    // Display index in right side of tableView from a to z who available in contactDict of keys
    func sectionIndexTitles(for tableView: UITableView) -> [String]? {
        return favoriteContacts.map{$0.key}
    }
    
    // each sectoin ke header hai usake andar a,b,c display karawane ke liye
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        guard section < favoriteContacts.count else {
            return nil
        }
        return favoriteContacts[section].key
    }
    
    //This method is called when the user commits a specific editing action on a row of a UITableView, such as deletion, insertion, or other custom actions.
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if(editingStyle == .delete){
            // Begins a series of method calls that insert, delete, or select rows and sections of the table view.
            favoriteContactsTableView.beginUpdates()
            // Remove an item from favoriteContacts array and append to removedFavoriteContacts
            removedFavoriteContacts.append(favoriteContacts[indexPath.section].value.remove(at: indexPath.row))
            // Remove an item from favoriteContactsTableView Cell
            favoriteContactsTableView.deleteRows(at: [indexPath], with: .fade)
            // Concludes a series of method calls that insert, delete, select, or reload rows and sections of the table view.
            favoriteContactsTableView.endUpdates()
        }
    }
}

//MARK: - UITableViewDelegate Methods
extension FavoritesViewController: UITableViewDelegate{
    // It allows to control whether a particular row in a UITableView can be edited. if true the user edit and flase then don't edit
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    // It allows to specify the editing style for a particular row in a UITableView when the table view is in editing mode. This function is called when the user tries to edit a row, such as by swiping left or right on the row. And assign more UITableViewCell.EditingStyle like .delete(minus sign red circle for delete a row), .insert(plus green circle for update a row) and .none(No editing controll)
    func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        return .delete
    }
}

//MARK: - ContactUpdateDelegate Methods
extension FavoritesViewController: ContactUpdatedDelegate{
    // This function call when add new contact
    func didAddNewContact() {
        getFavoriteContacts()
    }
    
    func didUpdateContact() {
        
    }
    
    
}
