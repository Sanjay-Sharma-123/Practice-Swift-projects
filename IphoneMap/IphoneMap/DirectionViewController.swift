//
//  DirectionViewController.swift
//  IphoneMap
//
//  Created by Zencolor on 12/02/24.
//

import UIKit
import MapKit
import CoreLocation

class DirectionViewController: UIViewController {
    //MARK: - DirectionViewController Variable Declaration
    @IBOutlet var mapView: MKMapView!
    @IBOutlet var sourceSearchBar: UISearchBar!
    @IBOutlet var destinationSearchBar: UISearchBar!
    @IBOutlet var sourceTableView: UITableView!
    @IBOutlet var destinationTableView: UITableView!
    var locationManager: CLLocationManager!
    @IBOutlet var mapTypeButton: UIButton!

    
    var TABLECELLIDENTIFIER = "searchPlaceResultCell"
    
    var sourceSearchCompleter = MKLocalSearchCompleter()
    var destinationSearchCompleter = MKLocalSearchCompleter()
    
    var sourceSearchResults = [MKLocalSearchCompletion]()
    var destinationSearchResults = [MKLocalSearchCompletion]()

    var sourceCoordinate: CLLocationCoordinate2D?
    var destinationCoordinate: CLLocationCoordinate2D?
    
    var mode:searchBarMode?
    var currentRoute: MKRoute?
    
    enum searchBarMode{
        case sourceSearchBar,destinationSearchBar
    }
    
    //MARK: - DirectionViewController Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
    
        sourceSearchCompleter.delegate = self
        destinationSearchCompleter.delegate = self

        // Hidden table view
        sourceTableView.isHidden = true
        destinationTableView.isHidden = true
        
        navigationController?.navigationBar.tintColor = UIColor.black
        locationManager = CLLocationManager()
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.startUpdatingLocation()
    }

}

//MARK: - User Defined/Action Methods
extension DirectionViewController{
    
    func searchAndDisplayLocation(searchText: String) {
        let geocoder = CLGeocoder()
        geocoder.geocodeAddressString(searchText) { placemarks, error in
            guard let placemark = placemarks?.first, let location = placemark.location else {
                print("Error geocoding location: \(error?.localizedDescription ?? "Unknown error")")
                return
            }
        
            // Update map region
            let span = MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
            let region = MKCoordinateRegion(center: location.coordinate, span: span)
            self.mapView.setRegion(region, animated: true)
            
            // Add a pin at the searched location
            let annotation = MKPointAnnotation()
            annotation.coordinate = location.coordinate
            annotation.title = placemark.name
            annotation.subtitle = placemark.locality
            self.mapView.addAnnotation(annotation)
        }
    }
    
    func searchForPlaces(searchText: String, searchMode: searchBarMode) {
            // Perform geocoding to convert the address to coordinates
        searchAndDisplayLocation(searchText: searchText)
            let geocoder = CLGeocoder()
            geocoder.geocodeAddressString(searchText) { (placemarks, error) in
                guard let placemark = placemarks?.first, error == nil else {
                    print("Error geocoding address: \(error?.localizedDescription ?? "Unknown error")")
                    return
                }
                
                // Update the coordinates based on which search bar was used
                if searchMode == .sourceSearchBar {
                    self.sourceCoordinate = placemark.location?.coordinate
                } else if searchMode == .destinationSearchBar {
                    self.destinationCoordinate = placemark.location?.coordinate
                }
                
                // If both source and destination are set, get directions
                if self.sourceCoordinate != nil, self.destinationCoordinate != nil {
                    self.showDirection()
                }
            }
        }
    
    // Function to handle press on button for changing map types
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
    

    @IBAction func goDirection(_ sender: UIButton){
        
        guard let sourceCoordi = sourceCoordinate, let destinationCoordi = destinationCoordinate else{
            return
        }
        
        fetchRoute(from: sourceCoordi, to: destinationCoordi)
    }
    
    
    func showDirection(){
        guard let sourceCoordi = sourceCoordinate, let destinationCoordi = destinationCoordinate else{
            return
        }
        
        // Remove previous annotations and overlays
        mapView.removeAnnotations(mapView.annotations)
        mapView.removeOverlays(mapView.overlays)
        
        // Add blue dot for the source
        let sourceAnnotation = MKPointAnnotation()
        sourceAnnotation.coordinate = sourceCoordi
        sourceAnnotation.title = "Your location"
        mapView.addAnnotation(sourceAnnotation)
        
        // Add red marker for the destination
        let destinationAnnotation = MKPointAnnotation()
        destinationAnnotation.coordinate = destinationCoordi
        destinationAnnotation.title = "Destination"
        mapView.addAnnotation(destinationAnnotation)
        
        fetchRoute(from: sourceCoordi, to: destinationCoordi)
    }
    
    
    
    func fetchRoute(from source: CLLocationCoordinate2D, to destination: CLLocationCoordinate2D) {
        // Remove previous route from the map
        if let polyline = currentRoute?.polyline {
            mapView.removeOverlay(polyline)
        }
        
        // Fetch new route
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: source))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: destination))
        request.transportType = .automobile
        // Calculate directions
        let directions = MKDirections(request: request)
        directions.calculate { response, error in
            guard let route = response?.routes.first, error == nil else {
                print("Error calculating route: \(error?.localizedDescription ?? "Unknown error")")
                return
            }
            
            // Keep track of the new route
            self.currentRoute = route
            
            // Get route and display on map
            self.mapView.addOverlay(route.polyline)
            
            // Zoom the map to fit the new route
            self.mapView.setVisibleMapRect(route.polyline.boundingMapRect, animated: true)
            
            // Get route and display on map
            let routeDirection = response!.routes[0]
            //                self.mapView.addOverlay(route.polyline, level: .aboveRoads)
            
            // Display time and distance
            let distanceFormatter = LengthFormatter()
            distanceFormatter.numberFormatter.maximumFractionDigits = 2
            let distance = Measurement(value: routeDirection.distance, unit: UnitLength.meters)
            let distanceInKilometers = distance.converted(to: .kilometers)
            let formattedDistance = distanceFormatter.string(fromValue: distanceInKilometers.value, unit: .kilometer)
            
            let travelTime = routeDirection.expectedTravelTime
            let travelTimeFormatter = DateComponentsFormatter()
            travelTimeFormatter.unitsStyle = .short
            let formattedTravelTime = travelTimeFormatter.string(from: travelTime)
            
            self.mapView.addOverlay(routeDirection.polyline)
            self.mapView.setVisibleMapRect(routeDirection.polyline.boundingMapRect, animated: true)
            
            // Display popup
            let alertController = UIAlertController(title: "Route Information", message: "Distance: \(formattedDistance) \nTime: \(formattedTravelTime!)", preferredStyle: .alert)
            alertController.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            self.present(alertController, animated: true, completion: nil)
            
        }
    }

}


    //MARK: - MKDirection Delegate Method
    extension DirectionViewController: MKMapViewDelegate{
        
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard annotation is MKPointAnnotation else {
                return nil
            }
            
            let identifier = "Annotation"
            var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier)
            if annotationView == nil {
                annotationView = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
                annotationView?.canShowCallout = true
            } else {
                annotationView?.annotation = annotation
            }
            
            if annotation.title == "Your location" {
                if let pinAnnotationView = annotationView as? MKMarkerAnnotationView {
                    pinAnnotationView.markerTintColor = .blue
                }
            } else if annotation.title == "Destination" {
                if let pinAnnotationView = annotationView as? MKMarkerAnnotationView {
                    pinAnnotationView.markerTintColor = .red
                }
            }
            
            return annotationView
        }
        
        // Delegate method to render the route on the map
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = UIColor.blue
                renderer.lineWidth = 5.0
    
                return renderer
            }
            return MKOverlayRenderer()
        }
    }


//MARK: - MapKit Location Manager Delegate Method
extension DirectionViewController: CLLocationManagerDelegate{
//    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
//        guard let userLocation = locations.last else { return }
//
//    }
}

//MARK: - MapKit Local Search Completer Delegate Methods
extension DirectionViewController:  MKLocalSearchCompleterDelegate{
    
    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        if completer == sourceSearchCompleter {
            sourceSearchResults = completer.results
            sourceTableView.reloadData()
        } else if completer == destinationSearchCompleter {
            destinationSearchResults = completer.results
            destinationTableView.reloadData()
        }
    }
    
    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        print("Search completor failed with error: \(error.localizedDescription)")
    }
}


//MARK: - UISearchBar Delegate methods
extension DirectionViewController: UISearchBarDelegate{
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchBar == sourceSearchBar {
            sourceSearchCompleter.queryFragment = searchText
            sourceTableView.isHidden = searchText.isEmpty  // Hide table view if search text is empty
        } else if searchBar == destinationSearchBar {
            destinationSearchCompleter.queryFragment = searchText
            destinationTableView.isHidden = searchText.isEmpty  // Hide table view if search text is empty
        }
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        guard let searchText = searchBar.text, !searchText.isEmpty else {
            // Handle empty search text
            return
        }
        if searchBar == self.sourceSearchBar{
            sourceTableView.isHidden = true
            searchForPlaces(searchText: searchText, searchMode: .sourceSearchBar)
        }else if searchBar == self.destinationSearchBar {
            destinationTableView.isHidden = true
            searchForPlaces(searchText: searchText, searchMode: .destinationSearchBar)
        }
        
        searchBar.resignFirstResponder()
        
    }
    
}

//MARK: - TableView  Data Source Methods
extension DirectionViewController: UITableViewDataSource{
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
       
        if tableView == sourceTableView {
            return sourceSearchResults.count
        } else if tableView == destinationTableView {
            return destinationSearchResults.count
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: TABLECELLIDENTIFIER, for: indexPath)
        if tableView == sourceTableView {
            cell.textLabel?.text = sourceSearchResults[indexPath.row].title
        } else if tableView == destinationTableView {
            cell.textLabel?.text = destinationSearchResults[indexPath.row].title
        }
        return cell
    }
}


//MARK: - TableView Delegate Method
extension DirectionViewController: UITableViewDelegate{
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if tableView == sourceTableView {
            sourceSearchBar.text = sourceSearchResults[indexPath.row].title
            sourceSearchBar.resignFirstResponder()
            sourceTableView.isHidden = true
            searchForPlaces(searchText: sourceSearchResults[indexPath.row].title, searchMode: .sourceSearchBar)
        } else if tableView == destinationTableView {
            destinationSearchBar.text = destinationSearchResults[indexPath.row].title
            destinationSearchBar.resignFirstResponder()
            destinationTableView.isHidden = true
            searchForPlaces(searchText: destinationSearchResults[indexPath.row].title, searchMode: .destinationSearchBar)
        }
    }
}
