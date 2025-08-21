//
//  SelectFavoriteContactsVC.swift
//  PhoneApp
//
//  Created by Zencolor on 12/03/24.
//

import UIKit

class AddCotactsToFavoriteContacts: UIViewController {
    
    //MARK: IBOutlet Declarations
    @IBOutlet var addBarButtonItem: UIBarButtonItem!
    @IBOutlet var cancelBarButtonItem: UIBarButtonItem!
    @IBOutlet var tableView: UITableView!
    @IBOutlet var searchFavoriteContacts: UISearchBar!
    
    //MARK: - Variable Declarations
    var favoriteContacts: [ContactEntity] = []
    var selectedContacts: [ContactEntity] = []
    let manager = DatabaseManager()
    let CONTACT_CELL_REUSE_IDENTIFIER = "ContactCell"
    var delegate: ContactUpdatedDelegate?
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        // Fetch favorite contacts from database
        favoriteContacts =  manager.fetchContacts()
        tableView.register(UINib(nibName: "ContactCell", bundle: nil), forCellReuseIdentifier: CONTACT_CELL_REUSE_IDENTIFIER)
        
    }
    
}

//MARK: - IBActoin Methods
extension AddCotactsToFavoriteContacts{
    @IBAction func addBarButtonItemTapped(_ sender: UIBarButtonItem){
        manager.addFavoriteContacts(favoriteContacts: selectedContacts)
        delegate?.didAddNewContact()
        dismiss(animated: true)
    }
    
    @IBAction func cancelBarButtonItemTappedd(_ sender: UIBarButtonItem){
        dismiss(animated: true)
    }
}


//MARK: - UITableViewDataSource Methods
extension AddCotactsToFavoriteContacts: UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        favoriteContacts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: CONTACT_CELL_REUSE_IDENTIFIER) as? ContactCell else{
            return UITableViewCell()
        }
        
        let favoriteContact = favoriteContacts[indexPath.row]
        
        cell.accessoryType = self.selectedContacts.contains(favoriteContact) ? .checkmark : .none
        cell.backgroundColor = self.selectedContacts.contains(favoriteContact) ? UIColor.systemTeal :  UIColor.clear
        cell.contacts = favoriteContact
        return cell
    }
    
    
}


//MARK: - UITableViewDelegate Methods
extension AddCotactsToFavoriteContacts: UITableViewDelegate{
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let favoriteContact = favoriteContacts[indexPath.row]
        
        if self.selectedContacts.contains(favoriteContact) {
            if let index = self.selectedContacts.firstIndex(of: favoriteContact) {
                self.selectedContacts.remove(at: index)
            }
        } else {
            self.selectedContacts.append(favoriteContact)
        }
        
        tableView.reloadRows(at: [indexPath], with: .automatic)
    }
}
