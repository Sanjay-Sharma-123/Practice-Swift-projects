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
    var favoriteContacts: [FavoriteContacts] = []
    var favoriteContactsTableCellIdentifier: String = "favoriteContact"
    let manager = DatabaseManager()
    
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        getContacts()
    }

}


//MARK: - IBAction Methods
extension  FavoritesViewController{
    @IBAction func addNewContact(_ sender: UIBarButtonItem){
        // Present AddNewContactViewController from the favoritesViewCotroller
        guard let addNewContactVC =  self.storyboard?.instantiateViewController(withIdentifier: "contactVC") as? ContactsViewController else{
            return
        }
//        addNewContactVC.delegate = self
        // Create root navigation controller for AddNewContactViewController
        let navigationController = UINavigationController(rootViewController: addNewContactVC)
        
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
    func getContacts(){
        //Insert ContactEntity array data in contacts
        favoriteContacts = manager.fetchFavoriteContacts()
        // Reload contact table Data
        favoriteContactsTableView.reloadData()
    }
    
    //Remove  favorite contacts
    func removeFavoriteContact(){
        favoriteContacts = manager.deleteFavoriteContact(favoriteContact: favoriteContacts)
        favoriteContactsTableView.reloadData()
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
        getContacts()
    }
    
    //When user click on done bar button item
    @objc func doneBarButtonPressed(){
        // Disable table editing mode
        favoriteContactsTableView.setEditing(false, animated: true)
        // Show edit bar button item in right bar button item in navigaton bar item
        self.navigationItem.rightBarButtonItem = editBarButton
        // Show add bar button item in right bar button item in navigation bar item
        self.navigationItem.leftBarButtonItem =  addBarButton
        removeFavoriteContact()
    }
}


//MARK: - UITAbleViewDataSource Methods
extension FavoritesViewController: UITableViewDataSource{
    // Tells the data source to return the number of rows in a given section of favoriteContactTableView
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // Count indes numbers in favoriteContact Array
        favoriteContacts.count
    }
    
    // Asks the data source for a cell to insert in a particular location of the favoriteContactTableView / Insert data in cell of favoriteContactTableView
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // To make reusable cell for reducing memory consumption and improve scrolling performance
        guard let cell = favoriteContactsTableView.dequeueReusableCell(withIdentifier: favoriteContactsTableCellIdentifier)else{
            return UITableViewCell()
        }
        
        // To give values from indexPath of favoriteContacts array to favoriteContact property
        let favoriteContact  =  favoriteContacts[indexPath.row]
        // Retrieves a default list content configuration for the cell’s style.
        var cellText = cell.defaultContentConfiguration()
        // Assign the first name and last name to the cellText from the favoriteContact array
        cellText.text = "\(favoriteContact.firstName ?? "") \(favoriteContact.lastName ?? "")"
        // Get the image path from the document directory and assign to imageURL
        let imageURL = URL.documentsDirectory.appending(component: favoriteContact.imageName ?? "").appendingPathExtension("png")
        // Assign the image from the imageURL path to image of cellText
        cellText.image = UIImage(contentsOfFile: imageURL.path)
        // Properties for configuring the image.
        var setImageSize = cellText.imageProperties
        // Set the width and height of the setImageSize
        setImageSize.maximumSize = CGSize(width: 50, height: 50)
        // Assign width and height to the cellText
        cellText.imageProperties  = setImageSize
        // Assign the all information of the cellText to cell for set first name, last name and image and image width and height to the cell
        cell.contentConfiguration = cellText
        // Return the cell to favoriteContactTableViewCell
        return cell
    }
    
    //This method is called when the user commits a specific editing action on a row of a UITableView, such as deletion, insertion, or other custom actions.
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if(editingStyle == .delete){
            // Begins a series of method calls that insert, delete, or select rows and sections of the table view.
            favoriteContactsTableView.beginUpdates()
            // Remove an item from favoriteContacts array
            favoriteContacts.remove(at: indexPath.row)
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
        getContacts()
    }
    
    func didUpdateContact() {
        
    }
    
    
}
