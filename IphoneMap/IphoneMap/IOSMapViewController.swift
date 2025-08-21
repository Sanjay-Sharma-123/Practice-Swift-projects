//
//  ViewController.swift
//  IphoneMap
//
//  Created by Zencolor on 09/02/24.
//

import UIKit
import MapKit
import CoreLocation

class IOSMapViewController: UIViewController {

    //MARK: - IOSMapViewController Variable Declarations
    @IBOutlet var mapView: MKMapView!
    @IBOutlet var directionView: UIView!
    var locationManager = CLLocationManager()
    @IBOutlet var searchBar: UISearchBar!
    @IBOutlet var placesTableView: UITableView!
    @IBOutlet var mapTypeButton: UIButton!
    
    var searchCompleter = MKLocalSearchCompleter()
    var searchResults = [MKLocalSearchCompletion]()
    
    let TABLECELLIDENTIFIER = "SearchPlaceResultCell"
    
    //MARK: - IOSMapViewController  Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        // Set up search completer
        searchCompleter.delegate = self
        searchBar.delegate = self
        
        // Hidden table view
        placesTableView.isHidden = true
        
        locationManager = CLLocationManager()
        //Ask for the authorization from the user
        locationManager.requestAlwaysAuthorization()
        //For use in the foreground
        locationManager.requestWhenInUseAuthorization()
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
       
            if(CLLocationManager.locationServicesEnabled()){
                locationManager.delegate = self
                locationManager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
                locationManager.startUpdatingLocation()
                locationManager.requestLocation()
            }

        }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.isNavigationBarHidden = true
        
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.isNavigationBarHidden = false
    }
    
}


//MARK: - User Action/Defined Methods

extension IOSMapViewController{
    
    @IBAction func mapTypeButtonTapped(_ sender: UIButton) {
        // Present an alert controller with map type options
        let alertController = UIAlertController(title: "Select Map Type", message: nil, preferredStyle: .actionSheet)
        
        let mapTypes: [(type: MKMapType, title: String)] = [
            (.standard, "Standard"),
            (.satellite, "Satellite"),
            (.satelliteFlyover, "Satellite Flyover"),
            (.hybrid, "Hybrid"),
            (.hybridFlyover, "Hybrid Flyover"),
            (.mutedStandard, "Muted Standard")
        ]
        
        for mapType in mapTypes {
            let action = UIAlertAction(title: mapType.title, style: .default) { _ in
                self.mapView.mapType = mapType.type
            }
            
            alertController.addAction(action)
        }
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        alertController.addAction(cancelAction)
        
        present(alertController, animated: true, completion: nil)
    }

    
    func searchForPlaces(query: String) {
        let searchRequest = MKLocalSearch.Request()
        searchRequest.naturalLanguageQuery = query
        let localSearch = MKLocalSearch(request: searchRequest)
        
        localSearch.start {(response, error) in
            guard let response = response, error == nil else {
                print("Error searching for places: \(error?.localizedDescription ?? "Unknown error")")
                return
            }
            
            // Display search results on the map
            self.mapView.removeAnnotations(self.mapView.annotations )
            
            for item in response.mapItems {
                let annotation = MKPointAnnotation()
                annotation.coordinate = item.placemark.coordinate
                annotation.title = item.name
                annotation.subtitle = item.placemark.title
                self.mapView.addAnnotation(annotation)
            }
            
            // Zoom to fit the search results
            self.mapView.showAnnotations(self.mapView.annotations , animated: true)
        }
    }
    
}


//MARK: - MapKit Location Manager Delegate Method
extension IOSMapViewController: CLLocationManagerDelegate{
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .restricted:
            locationManager.requestWhenInUseAuthorization()
        case .denied:
            return
        case .authorizedAlways:
            return
        case .authorizedWhenInUse:
            return
        default:
            locationManager.requestWhenInUseAuthorization()
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let userLocation = locations.last {
            print("LocationCoordinates\(userLocation.coordinate.latitude), \(userLocation.coordinate.longitude)")
            // Handle the user's location here
            // For example, update the map view with a pin or annotation
            manager.stopUpdatingLocation()
            let annotation = MKPointAnnotation()
            annotation.coordinate = userLocation.coordinate
            annotation.title = "You are here"
            mapView.addAnnotation(annotation)
            
            
            // Optionally, center the map on the user's location
            mapView.setCenter(userLocation.coordinate, animated: true)
            
            let region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: userLocation.coordinate.latitude, longitude: userLocation.coordinate.longitude), span: MKCoordinateSpan(latitudeDelta: 0.001, longitudeDelta: 0.001))
            mapView.setRegion(region, animated: true)
            
            
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print(error)
    }
    
}

//MARK: - MapKit Local Search Completer Delegate Methods
extension IOSMapViewController:  MKLocalSearchCompleterDelegate{
    
    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        searchResults = completer.results
        placesTableView.reloadData() // Reload table view with updated results
    }
    
    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        print("Autocomplete error: \(error.localizedDescription)")
    }
}


//MARK: - SearchBar Delegate methods
extension IOSMapViewController: UISearchBarDelegate{
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        searchCompleter.queryFragment = searchText
        placesTableView.isHidden = searchText.isEmpty // Hide table view if search text is empty
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        if let searchText = searchBar.text, !searchText.isEmpty {
            searchForPlaces(query: searchText)
        }
        searchBar.resignFirstResponder()
        placesTableView.isHidden = true // Hide table view after search button is clicked
        searchBar.text = ""
    }
}

//MARK: - TableView  Data Source Methods
extension IOSMapViewController: UITableViewDataSource{
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return searchResults.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: TABLECELLIDENTIFIER, for: indexPath)
        let searchResult = searchResults[indexPath.row]
        cell.textLabel?.text = searchResult.title
        return cell
    }
}


//MARK: - TableView Delegate Method
extension IOSMapViewController: UITableViewDelegate{
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedResult = searchResults[indexPath.row]
        searchBar.text = selectedResult.title
        searchForPlaces(query: selectedResult.title) // Perform search when a result is selected
        tableView.isHidden = true // Hide table view after selection
        searchBar.text = ""
        searchBar.resignFirstResponder()
    }
}
