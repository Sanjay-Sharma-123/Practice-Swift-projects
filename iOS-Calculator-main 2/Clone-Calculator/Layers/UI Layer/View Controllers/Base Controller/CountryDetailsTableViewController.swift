//
//  CountryDetailsTableViewController.swift
//  Clone-Calculator
//
//  Created by Zencolor on 22/08/24.
//

import UIKit

//MARK: - CountryDetailsTableViewController Protocol Method
protocol CountryDetailsTableViewControllerDelegate: AnyObject{
    func updateCountryMobileNumberCode(countryCode: String, countryName: String)
}



class CountryDetailsTableViewController: UITableViewController {

    //MARK: - IBOutlet Declarations
    @IBOutlet var countryNameSearchBar: UISearchBar!
    
    
    
    //MARK: - Variable Declarations
    var TABLE_VIEW_CELL_IDENTIFIER = "CountryDetailsCell"
    var countriesData: [Country] = []
    var filteredCountries: [Country] = []
    var isSearching = false
    var selectedCountryCode: String?
    var selectedCountryName: String?
    var delegate: CountryDetailsTableViewControllerDelegate?
    
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.tableView.register(UINib(nibName: "CountryDetailsTableViewCell", bundle: nil), forCellReuseIdentifier: TABLE_VIEW_CELL_IDENTIFIER)
        
        self.tableView.rowHeight = 44
        
        if !countriesData.isEmpty {
            tableView.reloadData()
        }
        
        countryNameSearchBar.delegate = self
        
        //Left bar button
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancelBarButton))
        
        
        //Right bar button item
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(doneBarButton))
        
        self.navigationItem.rightBarButtonItem?.isEnabled = false
        
        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false

        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        // self.navigationItem.rightBarButtonItem = self.editButtonItem
    }

    

    
    //MARK: - Objective C Functions
    @objc func cancelBarButton(_ sender: UIBarButtonItem){
        dismiss(animated: true, completion: nil)
    }
    
    
    @objc func doneBarButton(_ sender: UIBarButtonItem){
        delegate?.updateCountryMobileNumberCode(countryCode: selectedCountryCode!.replacingOccurrences(of: "+", with: ""), countryName: selectedCountryName!)
        dismiss(animated: true, completion: nil)
    }
    
    
    
    // MARK: - Table View Data Source  and Delegate Methods

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        return isSearching ? filteredCountries.count : countriesData.count
    }

    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = self.tableView.dequeueReusableCell(withIdentifier: TABLE_VIEW_CELL_IDENTIFIER, for: indexPath) as? CountryDetailsTableViewCell else{
            return UITableViewCell()
        }

        let countryDetails = isSearching ? filteredCountries[indexPath.row] : countriesData[indexPath.row]
        
        cell.countryDetails(countryDetails)
        cell.tintColor = .black
        if countryDetails.mobileCode == selectedCountryCode{
            cell.accessoryType = .checkmark
        }
        else{
            cell.accessoryType = .none
        }
        
        return cell
    }


    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedCountry = isSearching ? filteredCountries[indexPath.row] : countriesData[indexPath.row]
        
        navigationItem.rightBarButtonItem?.isEnabled = true
        selectedCountryCode = selectedCountry.mobileCode
        selectedCountryName = selectedCountry.countryName
        
        tableView.reloadData()  // Reload the table to update the checkmark
    }

}



//MARK: - UISearchBar Delegate Method
extension CountryDetailsTableViewController: UISearchBarDelegate{
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            isSearching = false
            filteredCountries = countriesData
        } else {
            isSearching = true
            let searchTextLowercased = searchText.lowercased()
            filteredCountries = countriesData.filter { country in
                return country.countryName.lowercased().contains(searchTextLowercased) ||
                country.code.lowercased().contains(searchTextLowercased)
            }
        }
        tableView.reloadData()
    }
    
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        isSearching = false
        searchBar.text = ""
        tableView.reloadData()
    }
}
