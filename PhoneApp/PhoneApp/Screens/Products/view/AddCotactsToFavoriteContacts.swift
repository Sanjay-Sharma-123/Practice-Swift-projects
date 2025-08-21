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
    var favoriteContacts: [(key: String, value: Array<ContactEntity>)] = []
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
        favoriteContacts =  manager.sectionTitleAndTitleArray()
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
        favoriteContacts[section].value.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: CONTACT_CELL_REUSE_IDENTIFIER) as? ContactCell else{
            return UITableViewCell()
        }
        
        let favoriteContact = favoriteContacts[indexPath.section].value[indexPath.row]
        
        cell.accessoryType = self.selectedContacts.contains(favoriteContact) ? .checkmark : .none
        cell.backgroundColor = self.selectedContacts.contains(favoriteContact) ? UIColor.systemTeal :  UIColor.clear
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
    
    
    
}


//MARK: - UITableViewDelegate Methods
extension AddCotactsToFavoriteContacts: UITableViewDelegate{
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let favoriteContact = favoriteContacts[indexPath.section].value[indexPath.row]
        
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


//MARK: - UISearchBarDelegate Methods

extension AddCotactsToFavoriteContacts: UISearchBarDelegate {
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.count > 0{
            favoriteContacts = manager.searchContacts(text: searchText)
        }
        else{
            favoriteContacts = manager.sectionTitleAndTitleArray()
        }
        tableView.reloadData()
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
        favoriteContacts =  manager.sectionTitleAndTitleArray()
        // Reload contactTableView
        tableView.reloadData()
    }
}
