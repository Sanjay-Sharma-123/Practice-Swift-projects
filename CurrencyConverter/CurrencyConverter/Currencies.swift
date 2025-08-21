//
//  Currencies.swift
//  CurrencyConverter
//
//  Created by Zencolor on 31/01/24.
//

import UIKit

enum Mode: String{
    case toCurrency, fromCurrency
}

protocol SelectCurrencyDelegate{
    func didSelectCurrency(currencyName: String?, mode: Mode)
}



class Currencies: UIViewController {
    
    @IBOutlet var currenciesSearchBar: UISearchBar!
    @IBOutlet var table: UITableView!
//    @IBOutlet var searchCurrencies: UISearchBar!
    var mode: Mode = .fromCurrency
    var currenciesList: [currenciesDataModel] = []
    var searchedCurrenciesList: [currenciesDataModel] = []
    var currenciesTableIdentifier: String = "cell"
    var delegate: SelectCurrencyDelegate?
    var currencyNameCheckMark: String?
    var searchingCurrenciesName = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.tintColor = .black
//        self.navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.yellow]

        if GlobalCurrenciesData.shared.globalCurrenciesList.isEmpty{
            let headers = [
                "X-RapidAPI-Key": "55d1709c2bmsh9e1ee0a33a90900p12cfdejsnd8f3314f5f54",
                "X-RapidAPI-Host": "currency-conversion-and-exchange-rates.p.rapidapi.com"
            ]
            
            var requestString = URLRequest(url: NSURL(string: "https://currency-conversion-and-exchange-rates.p.rapidapi.com/symbols")! as URL)
            requestString.httpMethod = "GET"
            requestString.allHTTPHeaderFields = headers
            
            
            let dataTask = URLSession.shared.dataTask(with: requestString as URLRequest, completionHandler: { (data, response, error) -> Void in
                if (error != nil) {
                    print(error as Any)
                } else {
                    let httpResponse = response as? HTTPURLResponse
                    //                print(httpResponse!)
                }
                if let data =  data{
                    if let json = try? JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions.mutableContainers) as? [String: Any]{
                        if let symbolDictionary = json["symbols"] as? NSDictionary{
                            for key in symbolDictionary.allKeys{
                                let currenciesDataModel = currenciesDataModel(id: key as! String, description: symbolDictionary[key] as! String)
                                self.currenciesList.append(currenciesDataModel)
                            }
                            GlobalCurrenciesData.shared.globalCurrenciesList = self.currenciesList
                            DispatchQueue.main.async{
                                self.table.reloadData()
                            }
                        }
                    }
                }
            })
            dataTask.resume()
        }
        else{
            self.currenciesList = GlobalCurrenciesData.shared.globalCurrenciesList
        }
//        currenciesSearchBar.delegate = self
        searchedCurrenciesList = GlobalCurrenciesData.shared.globalCurrenciesList
        }
        
            
}

//MARK: - UITableView Delegate Method
extension Currencies: UITableViewDelegate{
    // When user select a row
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if searchingCurrenciesName{
            self.delegate?.didSelectCurrency(currencyName: "\(searchedCurrenciesList[indexPath.row].id)", mode: mode)
        }
        else{
            self.delegate?.didSelectCurrency(currencyName: "\(currenciesList[indexPath.row].id)", mode: mode)
        }
        self.navigationController?.popViewController(animated: true)
    }
}


//MARK: - UITableView DataSource Methods

extension Currencies: UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if searchingCurrenciesName{
            return searchedCurrenciesList.count
        }
        else{
            return currenciesList.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = table.dequeueReusableCell(withIdentifier: currenciesTableIdentifier, for: indexPath) as UITableViewCell
        // For check mark black color
        cell.tintColor = UIColor.black
        if searchingCurrenciesName{
            let currencyName = searchedCurrenciesList[indexPath.row]
            cell.textLabel?.text = currencyName.id
            if currencyName.id == currencyNameCheckMark{
                cell.accessoryType = .checkmark
            }
            else{
                cell.accessoryType = .none
            }
        }
        else{
            cell.textLabel?.text = currenciesList[indexPath.row].id
            if currenciesList[indexPath.row].id == currencyNameCheckMark{
                cell.accessoryType = .checkmark
            }
            else{
                cell.accessoryType = .none
            }
        }
        return cell
    }
    
}

extension Currencies: UISearchBarDelegate{
    // This method updates filteredData based on the text in the Search Box
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        
        if searchText.count > 0{
            searchedCurrenciesList = currenciesList.filter { currency in
                currency.id.range(of: searchText, options: .caseInsensitive) != nil
            }
        }
        else{
//            searchedCurrenciesList = currenciesList
        }
        
        searchingCurrenciesName = true
        table.reloadData()
    }


    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        searchBar.showsCancelButton  = true
    }

    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.showsCancelButton = false
        searchingCurrenciesName = false
        searchBar.text = ""
        searchBar.resignFirstResponder()
        self.table.reloadData()
    }
}
