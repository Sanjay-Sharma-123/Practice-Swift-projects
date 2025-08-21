//
//  ViewController.swift
//  CurrencyConverter
//
//  Created by Zencolor on 31/01/24.
//

import UIKit

class CurrencyConverter: UIViewController {

    @IBOutlet var fromCurrencyName: UILabel!
    @IBOutlet var fromAmount: UITextField!
    @IBOutlet var toAmount: UITextField!
    @IBOutlet var toCurrencyName: UILabel!
    @IBOutlet var convertCurrencyButton: UIButton!
    @IBOutlet var activityIndicatorView: UIView!
    @IBOutlet var activityIndicator: UIActivityIndicatorView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        toAmount.isUserInteractionEnabled = false
        activityIndicator.hidesWhenStopped = true
        activityIndicatorView.isHidden = true
        activityIndicatorView.isUserInteractionEnabled = false
        
    }
}

//MARK: - User Action Methods
extension CurrencyConverter{
    @IBAction func fromCurrencies(_ sender: UIButton) {
        guard let currenciesVC = self.storyboard?.instantiateViewController(withIdentifier: "showCurrencies") as? Currencies else {
            return
        }
        currenciesVC.currencyNameCheckMark = fromCurrencyName.text
        currenciesVC.delegate = self
        currenciesVC.mode = .fromCurrency
        self.navigationController?.pushViewController(currenciesVC, animated: true)
    }
    

    @IBAction func toCurrencies(_ sender: UIButton) {
        guard let currenciesVC = self.storyboard?.instantiateViewController(withIdentifier: "showCurrencies") as? Currencies else {
            return
        }
        
        currenciesVC.currencyNameCheckMark = toCurrencyName.text
        currenciesVC.mode = .toCurrency
        currenciesVC.delegate = self
        self.navigationController?.pushViewController(currenciesVC, animated: true)
    }
    
    
    // Convert Currency
    @IBAction func convertCurrency(_ sender: UIButton) {
        guard let fromTextField = fromAmount.text, !fromTextField.isEmpty
        else{
            alertMessage()
            return
        }

        guard let currencyAmount = Int(fromTextField) else{
            alertMessage(title: "Enter a number", message: "Currency should be in numbers")
            return
        }
        
        guard currencyAmount > 0 else{
            alertMessage(title: "Enter number > 0", message: "Currency should be greater than 0")
            return
        }
        
        activityIndicatorView.isHidden = false
        activityIndicatorView.isUserInteractionEnabled = true
        activityIndicator.startAnimating()
        convertCurrencyButton.isEnabled = false
                let headers = [
                    "X-RapidAPI-Key": "55d1709c2bmsh9e1ee0a33a90900p12cfdejsnd8f3314f5f54",
                    "X-RapidAPI-Host": "currency-conversion-and-exchange-rates.p.rapidapi.com"
                ]
                let requestString = "https://currency-conversion-and-exchange-rates.p.rapidapi.com/convert?from=\(fromCurrencyName.text ?? "USD")&to=\(toCurrencyName.text ?? "INR")&amount=\(fromAmount.text ?? "1")"
        
                var request = URLRequest(url: URL(string: requestString)!)
        
                request.httpMethod = "GET"
                request.allHTTPHeaderFields = headers
        let currency = URLSession.shared.dataTask(with: request as URLRequest, completionHandler: { [self] (data, response, error) -> Void in
                    if (error != nil) {
                        print(error as Any)
                    } else {
                        let httpResponse = response as? HTTPURLResponse
//                        print(httpResponse!)
                    }
                    if let data =  data{
                        if let json = try? JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions.mutableContainers) as? [String: Any]{
                            if let resultCurrency = json["result"]{
                                DispatchQueue.main.async{
                                    self.activityIndicator.stopAnimating()
                                    self.activityIndicatorView.isHidden = true
                                    self.activityIndicatorView.isUserInteractionEnabled = false

                                    self.toAmount.text = String(format: "%.2f", resultCurrency as! CGFloat)
                                    self.convertCurrencyButton.isEnabled = true
                                    
                                }
                                
                            }
                        }
                    }
                })
        
                currency.resume()
                
            }
    
    //  Alert Message
    func alertMessage(title: String = "Fill from TextFields", message: String = "From TextField is mendatory. Please fill TextFields."){
        // Create alertBox
        let alertBox = UIAlertController(title: title, message: message, preferredStyle: .alert)
        // Create alertAction
        let alertAction = UIAlertAction(title: "OK", style: .default, handler: nil)
        // Add alertAction in alertBox
        alertBox.addAction(alertAction)
        // Display on screen
        present(alertBox, animated: true, completion: nil)
    }

}


//MARK: - User Defined Data Delegate Method
extension CurrencyConverter: SelectCurrencyDelegate{
    func didSelectCurrency(currencyName: String?, mode: Mode) {
        switch mode {
        case .fromCurrency:
            self.fromCurrencyName.text = currencyName
            self.toAmount.text = "\(0)"
        case .toCurrency:
            self.toCurrencyName.text = currencyName
            self.toAmount.text = "\(0)"
        }
    }
}
