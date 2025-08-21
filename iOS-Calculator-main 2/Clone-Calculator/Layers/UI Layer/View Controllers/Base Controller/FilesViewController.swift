//
//  FilesViewController.swift
//  Clone-Calculator
//
//  Created by Zencolor on 11/04/24.
//

//MARK: - FilesViewController Frameworks
import UIKit
import PhotosUI
import CryptoKit
import MBProgressHUD
import Compression
import ZIPFoundation
import StoreKit
import GoogleMobileAds
 

//MARK: - FilesViewController Protocols
protocol BarButtonItems: AnyObject{
    func updatePopoverButtonsValue(actionButtonData: ActionButtonData)
    func barButtonTypes(buttonType: BarButtonType)
    func updateSourceUrl(sourceUrl: URL, userName: String, selectedItems: [Content], multipleSelectionType: multipleItemsType, totalFolders: Int)
    func updateMultipleSelectionType(type: multipleItemsType, selctedtItems: [Content], totalFolders: Int)
    func updateCollectionView()
    func addCancelButton()
}


//MARK: - Enumurations Declaration
enum BarButtonType{
    case normal
    case move
    case paste
    case cancel
    case done
}

enum ContentType {
    case folder
    case image(MediaType)
    case video(MediaType)
    case enci
}

enum MediaType {
    case jpeg
    case png
    case mp4
}

//enum TypesOfItems{
//    case kind
//    case name
//    case size
//}

enum Appstate {
    case none
    case selected
}

enum multipleItemsType {
    case `true`
    case `false`
}

//MARK: - Structures Declaration
struct Content {
    var name: String
    let type: ContentType
    let path: URL
    let isProtected: Bool
    let sizeOrCount: String
}


struct MediaFile {
    let sizeOrCount: String
    var name: String
    let type: ContentType
    let path: URL
    let isProtected: Bool
}



//MARK: - FilesViewController Class
class FilesViewController: UIViewController {
    //MARK: - FilesViewController Enumuration Declaration
    enum urlSlash {
        case yes
        case not
        case empty
    }
    
    
    //MARK: -  IBOutlet Declarations
    @IBOutlet var collectionView: UICollectionView!
    @IBOutlet var searchBar: UISearchBar!
    @IBOutlet var tabBar: UITabBar!
    
    @IBOutlet var collectionViewBottomConstraint: NSLayoutConstraint!
    
    //MARK: - Variable Declarations
    var key: SymmetricKey?
    // Array to store folder URLs
    var actionButtonData: ActionButtonData?
    var folders: [Content] = []
    var selectedItems: [Content] = []
    var displayedFolders: [Content] = []
    var imageFiles: [Content] = []
    var videoFiles: [Content] = []
    var zipFiles: [Content] = []
    let reuseIdentifier = "FolderCell"
    let FILES_VIEW_CONTROLLER_IDENTIFIER = "FilesVC"
    let IMAGE_COLLECTION_VIEW_IDENTIFIER = "imageCollectionViewVC"
    var sourceUrlPath: URL? = nil
    var userName: String? = nil
    var barButtonType: BarButtonType = .normal
    var selectedMultipleItemsType: multipleItemsType = .false
    var delegate: BarButtonItems?
    var isFolderProtected: Bool? = nil
    var appState: Appstate = .none
    var totalFolders = 0
    var isSubscribe: Bool = false
    
    
    let productIdentifiers: Set<String> = ["com.avmlab.clacivault.unlockall.monthly", "com.avmlab.clacivault.unlockall.yearly"]
   
    lazy var folderUrl:  URL? = {
        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        return documentsDirectory
    }()
    
    
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        isSubscribe = CalciVaultGlobalFunctions.shared.isSubscribed()
        if !isSubscribe {
            unlockPremium()
        }
//        requestProducts()
//        refreshReceipt()
        self.tabBar.isHidden = true
        self.tabBar.delegate = self
        tabBar.selectedItem = .none
        tabBar.isUserInteractionEnabled = false
        
        self.actionButtonData = CalciVaultGlobalFunctions.shared.actionButtonData
        
        //Set the left and right bar button items
        navigationBarButtonItems()
        
        // Load initial folders (if any)
        loadFolders()
        
        //Set the delegate and register the nib file
        collectionViewActivity()
        collectionView.allowsMultipleSelection = true
        // Set up search bar
        searchBar.delegate = self
        searchBar.placeholder = "Search Here"
        
        // Long press any cell of collection view
        longPressOnItems()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if self.navigationController != nil{
            self.navigationController?.navigationBar.titleTextAttributes  = [.foregroundColor: UIColor.black]
        }
       
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
//        if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
//            appDelegate.showInterstitialAd(viewController: self)
//        }
        
    }
    
    
    
    //MARK: - In-App Purchase UDF Methods
    
    /*
     Handle receipt validation
     Fetch the receipt(using appStoreReceiptURL from the Bundle class)
     Send the receipt to the server
     Verify the receipt signature using a public key
     Decode to validate the receipt
     Check the Bundle ID
     Verify product IDs and quantity
     Check the expiry date for subscriptions
     Record a purchase
     
     */
    // Instance method to request products
    func requestProducts() {
        // Access the stored property using 'self'
        let productRequest = SKProductsRequest(productIdentifiers: productIdentifiers)
        productRequest.delegate = self
        productRequest.start()
    }
    
    
    //Get receipt using `appStoreReceiptURL` from the Bundle class.
    func fetchReceiptData() -> Data? {
        // Get the receipt URL
        guard let receiptURL = Bundle.main.appStoreReceiptURL, FileManager.default.fileExists(atPath: receiptURL.path) else {
            print("No receipt URL found")
            return nil
        }
        
        do {
            // Load the receipt data from the URL
            let receiptData = try Data(contentsOf: receiptURL)
            return receiptData
        } catch {
            print("Failed to load receipt data: \(error)")
            return nil
        }
    }
    
    
    //For simplicity and testing purposes, validate locally using Apple’s sandbox or production environment:
    func validateReceiptLocally(receiptData: Data) {
        // Base64 encode the receipt data
        let receiptString = receiptData.base64EncodedString(options: [])
        
        // Create the request payload for validation
        let requestContents: [String: Any] = [
            "receipt-data": receiptString,
            "password": "4Ze6YccrS_DeaSu" // If the receipt is for an auto-renewable subscription
        ]
        
        // Convert the request payload to JSON
        guard let requestData = try? JSONSerialization.data(withJSONObject: requestContents, options: []) else { return }
        
        // Create the URL for the receipt validation service (use sandbox URL for testing)
        guard let validationURL = URL(string: "https://sandbox.itunes.apple.com/verifyReceipt") else { return }
        
        var request = URLRequest(url: validationURL)
        request.httpMethod = "POST"
        request.httpBody = requestData
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Send the request to Apple's validation server
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data, error == nil else {
                print("Failed to validate receipt: \(error?.localizedDescription ?? "Unknown error")")
                return
            }
            
            do {
                // Parse the response JSON
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                    print("Receipt validation response: \(json)")
                    
                    // Check the status and purchase information
                    if let status = json["status"] as? Int, status == 0 {
                        if let receipt = json["receipt"] as? [String: Any],
                           let inApp = receipt["in_app"] as? [[String: Any]] {
                            // Loop through purchases
                            for purchase in inApp {
                                if let productId = purchase["product_id"] as? String {
                                    print("Purchased: \(productId)")
                                    // Check if the product ID matches your IAP products
                                }
                            }
                        } else {
                            print("No in-app purchase found in the receipt.")
                        }
                    } else {
                        print("Receipt validation failed with status: ")//\(status)
                    }
                }
            } catch {
                print("Failed to parse receipt validation response: \(error)")
            }
        }
        
        task.resume()
    }
    
    //Validate a receipt directly from the app using Apple’s sandbox or production servers
    func validateReceipt(completion: @escaping (Bool) -> Void) {
        guard let receiptData = fetchReceiptData()?.base64EncodedString() else {
            completion(false)
            return
        }
        
        let url = URL(string: "https://sandbox.itunes.apple.com/verifyReceipt")! // Use production URL for live apps.
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = [
            "receipt-data": receiptData,
            "password": "your_shared_secret" // App-specific shared secret from App Store Connect
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: requestBody, options: [])
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data, error == nil else {
                completion(false)
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                    // Check the status field for validation success
                    if let status = json["status"] as? Int, status == 0 {
                        // Parse the receipt to check for subscription status
                        if let receipt = json["receipt"] as? [String: Any],
                           let inApp = receipt["in_app"] as? [[String: Any]] {
                            // Check subscription expiration date
                            for purchase in inApp {
                                if let expiresDateStr = purchase["expires_date"] as? String {
                                    let formatter = ISO8601DateFormatter()
                                    if let expiresDate = formatter.date(from: expiresDateStr), expiresDate > Date() {
                                        completion(true) // Active subscription
                                        return
                                    }
                                }
                            }
                        }
                    }
                }
                completion(false) // No active subscription
            } catch {
                completion(false)
            }
        }
        task.resume()
    }


    
    //Refresh the Receipt if Missing `SKReceiptRefreshRequest`
    func refreshReceipt() {
        let request = SKReceiptRefreshRequest()
        request.delegate = self
        request.start()
    }
    
    func requestDidFinish(_ request: SKRequest) {
        print("Receipt refreshed successfully.")
        // Fetch the updated receipt
        if let receiptData = fetchReceiptData() {
            // Use the refreshed receipt
            let receiptString = receiptData.base64EncodedString(options: [])
            validateReceiptLocally(receiptData: receiptData)
            isSubscribe = true
            print("Refreshed Receipt Data: \(receiptString)")
        }
        else{
            isSubscribe = false
        }
    }
    
    
    func showAdd(completion: @escaping () -> Void) {
        if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
            appDelegate.showInterstitialAd(viewController: self, completion: completion)
        } else {
            // If ad not available, proceed immediately
            completion()
        }
    }

    
    
    
    //MARK: - FilesViewController Methods
    func countImagesAndVideos(atPath path: String) -> Int {
        let fileManager = FileManager.default
        let imageExtensions = ["jpg", "jpeg", "png", "gif"]
        let videoExtensions = ["mp4"]
        var totalCountImagesAndVideos = 0
        
        do {
            // Get the list of all items in the directory at the specified path
            let items = try fileManager.contentsOfDirectory(atPath: path)
            
            // Filter images and videos based on their extensions
            let images = items.filter { item in
                imageExtensions.contains((item as NSString).pathExtension.lowercased())
            }
            
            let videos = items.filter { item in
                videoExtensions.contains((item as NSString).pathExtension.lowercased())
            }
            
            totalCountImagesAndVideos += images.count
            totalCountImagesAndVideos += videos.count
            // Return the count of images and videos
            return totalCountImagesAndVideos
        } catch {
            print("Error reading contents of directory: \(error)")
            return totalCountImagesAndVideos
        }
    }
    
    
    func inAppPurchaseDetails(){
        guard let inAppPurchasePopOver = storyboard?.instantiateViewController(identifier: "InAppPurchase")  as? InAppPurchaseViewController else {
            return
        }
        
        inAppPurchasePopOver.modalPresentationStyle   = .fullScreen
        present(inAppPurchasePopOver, animated: true)
    }
    
    func checkNameSizeAndKindType(){
        var buttonName: ActionButtonNames?
        for index in actionButtonData!.sortedButtons {
            if index.isCheckMarked == true{
                buttonName = index.buttonName
            }
        }
        
        switch buttonName{
        case .name:
            sortFilesNameWise()
            
        case .size:
            sortFilesSizeWise()
            
        case .kind:
            sortFilesKindWise()
            
        default:
            break
        }
    }
    
    func sortFilesNameWise(){
        // Append image and video files to the folders array
        self.folders.append(contentsOf: self.imageFiles)
        
        // Append image and video files to the folders array
        self.folders.append(contentsOf: self.videoFiles)
        
        //Append zip files to the folders array
        self.folders.append(contentsOf: self.zipFiles)
        
        //Sort the folders array alphabetically
        self.folders.sort{$0.path.lastPathComponent.lowercased() < $1.path.lastPathComponent.lowercased() }
        
    }
    
    func sortFilesSizeWise(){
        let folder = folders
        var sizeArray: [MediaFile] = []
        var mediaArray: [Content] = []
        mediaArray.append(contentsOf: self.imageFiles)
        mediaArray.append(contentsOf: self.videoFiles)
        mediaArray.append(contentsOf: self.zipFiles)
        for media in mediaArray{
            sizeArray.append(MediaFile(sizeOrCount: media.sizeOrCount, name: media.name, type: media.type, path: media.path, isProtected: media.isProtected))
        }
        
        // Sort the sizeArray with size wise
        sizeArray.sort(by: {$0.sizeOrCount > $1.sizeOrCount})
        mediaArray = []
        for url in sizeArray{
            mediaArray.append(Content(name: url.name, type: url.type, path: url.path, isProtected: url.isProtected, sizeOrCount: url.sizeOrCount))
        }
        
        folders = mediaArray
        sizeArray = []
        for fld in folder{
            sizeArray.append(MediaFile(sizeOrCount: fld.sizeOrCount, name: fld.name, type: fld.type, path: fld.path, isProtected: fld.isProtected))
        }
        sizeArray.sort(by: {$0.sizeOrCount > $1.sizeOrCount})
        mediaArray = []
        for folderContent in sizeArray{
            folders.append(Content(name: folderContent.name, type: folderContent.type, path: folderContent.path, isProtected: folderContent.isProtected, sizeOrCount: folderContent.sizeOrCount))
        }
        
        
    }
    
    func filecount(path: URL) -> Int{
        var totalFiles = 0
        do {
            // Get the list of all items in the Documents directory
            let contents = try FileManager.default.contentsOfDirectory(atPath: path.path)
            totalFiles = contents.count
        } catch {
            // Handle the error if there's an issue accessing the directory
            print("Error accessing Documents directory: \(error)")
        }
        return totalFiles
    }
    
    
    func getMemorySizeOfImageAndVideo(path: URL) -> String?{
        do{
            let fileSize = try path.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
            let fileSizeString = ByteCountFormatter.string(fromByteCount: Int64(fileSize), countStyle: .file)
            return fileSizeString
        }
        catch{
            print(error)
        }
        return nil
    }
    
    func sortFilesKindWise(){
        // Append image and video files to the folders array
        self.folders.append(contentsOf: self.imageFiles)
        
        // Append image and video files to the folders array
        self.folders.append(contentsOf: self.videoFiles)
        
        //Append zipFiles to the folders array
        self.folders.append(contentsOf: self.zipFiles)
    }
    
    
    // Add long press gesture recognizer to the collection view
    func longPressOnItems(){
            let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
            // Set the minimum press duration to 0.3 seconds
            longPressGesture.minimumPressDuration = 0.3
            collectionView.addGestureRecognizer(longPressGesture)
    }

    
    func collectionViewActivity(){
        // Register cell classes
        self.collectionView.register(UINib(nibName: "FolderCell", bundle: nil), forCellWithReuseIdentifier: reuseIdentifier)
        // Configure collection view
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = UIColor(named: "White")
    }
    
    
    // Navigation bar buttons
    func navigationBarButtonItems(){
        if barButtonType == .normal{
            //            self.navigationItem.title = title
            //For left bar button item
            navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Back", style: .plain, target: self, action: #selector(backBarButton))
            
            //For right bar button item
            navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "gearshape"), style: .plain, target: self, action: #selector(gearButton(sender:)))
        }
        else if barButtonType == .move{
            navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Move", style: .plain, target: self, action: #selector(moveButtonTapped(_:)))
        }
        else if barButtonType == .paste{
            navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Paste", style: .plain, target: self, action: #selector(pastebarButton(_:)))
        }
        else if barButtonType == .cancel{
            navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancelBarButton(_:)))
        }
        else if barButtonType == .done{
            navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(doneBarButton(_:)))
        }
    }
    
    
    // Load existing folders from the documents directory
    func loadFolders() {
        
        guard let folderURL = self.folderUrl else{
            return
        }
        
        do {
            // Get contents of the documents directory
            let directoryContents = try FileManager.default.contentsOfDirectory(at: folderURL, includingPropertiesForKeys: nil, options: [])
            
            // Filter to get only directories
            self.folders = directoryContents.filter { url in
                var isDirectory: ObjCBool = false
                FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory)
                return isDirectory.boolValue
            }.map { url in
                let password = getPassword(path: url)
                let isFolderProtected = password.isEmpty ? false : true
                let size = filecount(path: url)
                return Content(name: url.lastPathComponent, type: .folder, path: url, isProtected: isFolderProtected, sizeOrCount: String(size))
            }
            
            //Sort the folders array alphabetically
            self.folders.sort{$0.path.lastPathComponent.lowercased() < $1.path.lastPathComponent.lowercased() }
            
            // Filter to get only image files
            self.imageFiles = directoryContents.filter { url in
                return url.pathExtension.lowercased() == "png" || url.pathExtension.lowercased() == "jpeg"
            }.map { url in
                let pathType: ContentType
                switch url.pathExtension.lowercased(){
                case "png":
                    pathType = .image(.png)
                    
                case "jpeg":
                    pathType = .image(.jpeg)
                    
                default:
                    pathType = .image(.jpeg)
                    print("Path extention is empty.")
                }
                
                let size = getMemorySizeOfImageAndVideo(path: url)
                return Content(name: url.lastPathComponent, type: pathType, path: url, isProtected: false, sizeOrCount: size ?? "0")
            }
            
            //Sort the imageFiles array alphabetically
            self.imageFiles.sort{$0.path.lastPathComponent.lowercased() < $1.path.lastPathComponent.lowercased() }
            
            
            // Filter to get only video files
            self.videoFiles = directoryContents.filter { url in
                return url.pathExtension.lowercased() == "mp4"
            }.map { url in
                let size = getMemorySizeOfImageAndVideo(path: url)
                return Content(name: url.lastPathComponent, type: .video(.mp4), path: url, isProtected: false, sizeOrCount: size ?? "0")
            }
            
            //Sort the videoFiles array alphabetically
            self.videoFiles.sort{$0.path.lastPathComponent.lowercased() < $1.path.lastPathComponent.lowercased()
            }
            
            //Filter to get only zip files
            self.zipFiles = directoryContents.filter { url in
                return url.pathExtension.lowercased() == "enci" || url.pathExtension.lowercased() == "encf"
            }.map { url in
                let size = getMemorySizeOfImageAndVideo(path: url)
                return Content(name: url.lastPathComponent, type: .enci, path: url, isProtected: false, sizeOrCount: size ?? "0")
            }
            
            //Sort the zipFiles array alphabetically
            self.zipFiles.sort{$0.path.lastPathComponent.lowercased() < $1.path.lastPathComponent.lowercased() }
            
            checkNameSizeAndKindType()
            
            self.displayedFolders = self.folders
            
            DispatchQueue.main.async {
                self.collectionView.reloadData()
                MBProgressHUD.hide(for: self.view, animated: true)
            }
        } catch {
            MBProgressHUD.hide(for: self.view, animated: true)
            print("Error loading folders: \(error.localizedDescription)")
        }
        
    }
    
    func filterAndReloadData(searchQuery: String?) {
        if let query = searchQuery, !query.isEmpty {
            // Filter the allFolders array based on the search query
            displayedFolders = folders.filter { $0.path.lastPathComponent.lowercased().contains(query.lowercased()) }
        } else {
            // Show all folders if search query is empty
            displayedFolders = folders
        }
        
        // Reload the collection view
        collectionView.reloadData()
    }
    
    func getPassword(path: URL) -> String{
        let name = "\(self.folderUrl!.lastPathComponent)_\(path.lastPathComponent)"
        let password = CalciVaultGlobalFunctions.shared.getPassword(userName: name)
        
        return password
    }
    
    
    
    //MARK: - CollectionView Delegate UDF Methods
    func didSelectFolder(urlContent: Content){
        let isFolderProtected = urlContent.isProtected
        if isFolderProtected{
            showCustomAlertVC(for: urlContent, titleLabel: "Password", warningLabel: "You entered wrong password", placeholder: "Enter your password", mode: .folderPasswordOpen)
        }
        else{
            guard let navigationController = self.navigationController,
                  let fileVC = self.storyboard?.instantiateViewController(identifier: FILES_VIEW_CONTROLLER_IDENTIFIER) as? FilesViewController else {
                return
            }
            
            fileVC.sourceUrlPath = sourceUrlPath
            fileVC.userName = userName
            fileVC.totalFolders = totalFolders
            fileVC.selectedMultipleItemsType = selectedMultipleItemsType
            fileVC.selectedItems = selectedItems
            fileVC.delegate = self
            fileVC.barButtonType = barButtonType
            fileVC.folderUrl = urlContent.path
            fileVC.title = urlContent.path.lastPathComponent
            navigationController.pushViewController(fileVC, animated: true)
        }
    }

    func didSelectImageOrVideo(urlContent: Content, indexPath: IndexPath) {
//        showAdd { [weak self] in
//            guard let self = self else { return }
            guard let imageVC = self.storyboard?.instantiateViewController(withIdentifier: IMAGE_COLLECTION_VIEW_IDENTIFIER) as? imageCollectionViewVC else {
                return
            }
            
            let totalItems = self.filesCounter()
            
            self.imageFiles.append(contentsOf: self.videoFiles)
            imageVC.imagesUrlList = self.imageFiles
            imageVC.selectedImageIndexPath = IndexPath(item: indexPath.row - totalItems, section: 0)
            let navigationController =  UINavigationController(rootViewController: imageVC)
            navigationController.modalPresentationStyle = .fullScreen
            self.present(navigationController, animated: true)
//        }
    }

    
    
    func getSelectedDirectories() -> [Content] {
        var selectedDirectories: [Content] = []
        
        if let selectedIndexPaths = collectionView.indexPathsForSelectedItems {
            for indexPath in selectedIndexPaths {
                let selectedItem = displayedFolders[indexPath.item]
                selectedDirectories.append(selectedItem)
            }
        }
        // Sort the array so that items with `isProtected` as true are at the end
        selectedDirectories.sort { !$0.isProtected && $1.isProtected }
        
        return selectedDirectories
    }
    
    
    
    
    //MARK: - LongPressPopOverVCDelegate(handlePopOverButtonAction) Methods
    func renameFolder(path: Content){
        isFolderProtected = path.isProtected
        if isFolderProtected == false{
            showCustomAlertVC(for: path, titleLabel: "Rename Folder", warningLabel: "Choose another name, this name already exists.", placeholder: path.path.lastPathComponent, mode: .rename)
        }
        else{
            showCustomAlertVC(for: path, titleLabel: "Password", warningLabel: "You entered wrong Password.", placeholder: "Enter your password", mode: .folderProtectedRename)
        }
    }
    
    func showCustomAlertVC(for path: Content, titleLabel: String, warningLabel: String, placeholder: String, mode: TypeOfAlert) {
        guard let renamePopover = storyboard?.instantiateViewController(identifier: "customAlertVC") as? CustomAlertViewController else{
            return
        }
        
        renamePopover.delegate = self
        renamePopover.titleLbl = titleLabel
        renamePopover.textFieldPlaceholder = placeholder
        renamePopover.warningLbl = warningLabel
        renamePopover.directoryUrl = self.folderUrl!
        renamePopover.directoryContents = path
        
        renamePopover.mode = mode
        
        renamePopover.modalPresentationStyle = .popover
        
        let renamePopoverPresentationVC = renamePopover.popoverPresentationController
        renamePopoverPresentationVC?.delegate = self
        
        renamePopoverPresentationVC?.permittedArrowDirections = UIPopoverArrowDirection(rawValue: 0)
        
        renamePopoverPresentationVC?.sourceView = self.view
        renamePopoverPresentationVC?.sourceRect = CGRect(x: Int(UIScreen.main.bounds.midX), y: Int(UIScreen.main.bounds.midY), width: 0, height: 0)
       
        
        renamePopover.preferredContentSize = CGSize(width: UIScreen.main.bounds.width, height: 220)
        
        present(renamePopover, animated: true, completion: nil)
        
    }
    
    
    func renameFolderName(atPath path: URL, newName: String) {
        // Determine the new path based on whether it's a folder or file
        let newPath: URL
        if path.pathExtension.isEmpty {
            newPath = path.deletingLastPathComponent().appendingPathComponent(newName)
        } else {
            newPath = path.deletingLastPathComponent().appendingPathComponent("\(newName).\(path.pathExtension)")
        }
    
        moveItemAtSourceToDestination(at: path, to: newPath)
    }
    
    
    func getUniquePath(at path: URL) -> URL {
        let fileManager = FileManager.default
        var uniquePath = path
        var suffix = 1
        
        while fileManager.fileExists(atPath: uniquePath.path) {
            let fileName = path.deletingPathExtension().lastPathComponent
            let fileExtention = path.pathExtension.isEmpty ? "" : ".\(path.pathExtension)"
            uniquePath = path.deletingLastPathComponent().appendingPathComponent("\(fileName)_\(suffix)\(fileExtention)")
            suffix += 1
        }
        
        return uniquePath
    }
    
    
    func copyFolder(path: URL){
        barButtonType = .paste
        navigationBarButtonItems()
        sourceUrlPath = path
    }
    
    func isCopiedFolderProtected(path: Content){
        let isProtected = path.isProtected
        if isProtected{
            showCustomAlertVC(for: path, titleLabel: "Copy Folder", warningLabel: "Wrong password", placeholder: "Enter your password", mode: .copyProtectedFolder)
        }
        else{
            copyFolder(path: path.path)
        }
    }
    
    
    func copyItemSourceToDestination(at source: URL, to destination: URL){
        do {
            // Copy the folder to the new location with the unique name
            try FileManager.default.copyItem(at: source, to: destination)
            totalFolders += 1
            var password = ""
            if selectedMultipleItemsType == .true{
                let name = userName!+"_\(source.lastPathComponent)"
                password = CalciVaultGlobalFunctions.shared.getPassword(userName: name)
            }
            else{
                password = CalciVaultGlobalFunctions.shared.getPassword(userName: self.userName!)
            }

            if !password.isEmpty{
                let name = "\(self.folderUrl!.lastPathComponent)_\(destination.lastPathComponent)"
                    CalciVaultGlobalFunctions.shared.savePassword(userName: name, password: password)
            }
            loadFolders()
            scrollToItem(itemUrl: destination, slash: .yes)
        } catch {
            print("Error duplicating folder: \(error.localizedDescription)")
        }
    }
    
    func moveItemAtSourceToDestination(at source: URL, to destination: URL){
        let shared = CalciVaultGlobalFunctions.shared
        var password = ""
        let name = "\(folderUrl!.lastPathComponent)_\(destination.lastPathComponent)"
        do {
            // Move the folder from source to destination
            try FileManager.default.moveItem(at: source, to: destination)
            
            if selectedMultipleItemsType == .true{
                password = shared.getPassword(userName: self.userName!+"_\(source.lastPathComponent)")
                shared.deletePassword(username: self.userName!+"_\(source.lastPathComponent)")
            }
            else{
                password = shared.getPassword(userName: self.userName!)
                shared.deletePassword(username: self.userName!)
            }
            shared.savePassword(userName: name, password: password)
            loadFolders() // Assuming loadFolders() is defined elsewhere
            scrollToItem(itemUrl: destination, slash: .yes)
        } catch {
            print("Error moving folder: \(error.localizedDescription)")
        }
    }
    
    
    // For duplicate the folder
    func duplicateFolder(path: Content) {
        MBProgressHUD.showAdded(to: self.view, animated: true)
        //Get unique path for duplicate folder
        let duplicatePath = getUniquePath(at: path.path)
        //Get folder password
        let password = getPassword(path: path.path)
        if !password.isEmpty{
            let name = "\(self.folderUrl!.lastPathComponent)_\(duplicatePath.lastPathComponent)"
            //Create same password for duplicate folder
            CalciVaultGlobalFunctions.shared.savePassword(userName: name, password: password)
        }
        copyItemSourceToDestination(at: path.path, to: duplicatePath)
    }
    
    func protectedFolderClone(path: Content){
        isFolderProtected = path.isProtected
        if isFolderProtected!{
            showCustomAlertVC(for: path, titleLabel: "Duplicate folder", warningLabel: "You entered wrong password", placeholder: "Enter your password", mode: .duplicate)
        }
        else{
            duplicateFolder(path: path)
        }
    }
    
    func moveFolder(path: Content){
        barButtonType = .move
        navigationBarButtonItems()
        sourceUrlPath = path.path
        if self.navigationController?.viewControllers.count == 1{
            if self.barButtonType == .move{
                navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancelBarButton(_:)))
            }
        }
    }
    
    func isMovedFolderProtected(path: Content){
        if path.isProtected{
            showCustomAlertVC(for: path, titleLabel: "Move Folder", warningLabel: "Wrong password", placeholder: "Enter your password", mode: .moveProtectedFolder)
        }
        else{
            moveFolder(path: path)
        }
    }
    
    func isProtectShareFolder(path: Content){
        if path.isProtected{
            showCustomAlertVC(for: path, titleLabel: "Share Folder", warningLabel: "Wrong password", placeholder: "Enter your password", mode: .share)
        }
        else{
            shareFiles(itemUrl: [path.path])
        }
    }
    
    
    func shareFiles(itemUrl: [URL]) {
        // Check if the file exists at the given URL
//        guard FileManager.default.fileExists(atPath: itemUrl.path) else {
//            print("File does not exist at \(itemUrl.path)")
//            return
//        }
        
        // Create the array of items to share
        let shareItems: [Any] = itemUrl
        
        // Initialize the UIActivityViewController with the items to share
        let activityViewController = UIActivityViewController(activityItems: shareItems, applicationActivities: nil)
        
        // Present the activity view controller
        self.present(activityViewController, animated: true, completion: nil)
    }
//    func createPassword(folderPath: Content){
//        guard let folderPasswordVC = storyboard?.instantiateViewController(identifier: "fldPasswordVC") as? FolderPasswordViewController else{
//            return
//        }
//        //        folderPasswordVC.delegate = self
//        folderPasswordVC.folderPath = folderPath.path
//        folderPasswordVC.isForgotPassword = true
//        folderPasswordVC.modalPresentationStyle = .popover
//        
//        let popoverPresentationController = folderPasswordVC.popoverPresentationController
//        popoverPresentationController?.delegate = self
//        
//        popoverPresentationController?.permittedArrowDirections = UIPopoverArrowDirection(rawValue: 0)
//        
//        popoverPresentationController?.sourceView = self.view
//        popoverPresentationController?.sourceRect = CGRect(x: Int(UIScreen.main.bounds.midX), y: Int(UIScreen.main.bounds.midY), width: 0, height: 0)
//        
//        let width = UIScreen.main.bounds.width
//        _ = UIScreen.main.bounds.height
//        
//        folderPasswordVC.preferredContentSize = CGSize(width: width, height: 300)
//        
//        present(folderPasswordVC, animated: true, completion: nil)
//    }
    
    func createPassword(folderPath: Content, isForgot: Bool){
        guard let folderPasswordVC = storyboard?.instantiateViewController(identifier: "fldPasswordVC") as? FolderPasswordViewController else{
            return
        }
        folderPasswordVC.delegate = self
        folderPasswordVC.folderPath = folderPath.path
        folderPasswordVC.folderDirectory = self.folderUrl!
        folderPasswordVC.isForgotPassword = isForgot
        folderPasswordVC.modalPresentationStyle = .popover
        
        let popoverPresentationController = folderPasswordVC.popoverPresentationController
        popoverPresentationController?.delegate = self
        
        popoverPresentationController?.permittedArrowDirections = UIPopoverArrowDirection(rawValue: 0)
        
        popoverPresentationController?.sourceView = self.view
        popoverPresentationController?.sourceRect = CGRect(x: Int(UIScreen.main.bounds.midX), y: Int(UIScreen.main.bounds.midY), width: 0, height: 0)
        
        let width = UIScreen.main.bounds.width
        _ = UIScreen.main.bounds.height
        
        folderPasswordVC.preferredContentSize = CGSize(width: width, height: 300)
        
        present(folderPasswordVC, animated: true, completion: nil)
    }
    
    
    
    func updatePassword(folderPath: Content){
        guard let updatePasswordPopOverVC = storyboard?.instantiateViewController(withIdentifier: "updatePasswordVC") as? UpdatePasswordPopOverVC else {
            return
        }
        
        let name = "\(self.folderUrl!.lastPathComponent)_\(folderPath.path.lastPathComponent)"
        updatePasswordPopOverVC.delegate = self
        updatePasswordPopOverVC.folderName = name
        updatePasswordPopOverVC.modalPresentationStyle = .popover
        
        let popoverPresentationController = updatePasswordPopOverVC.popoverPresentationController
        popoverPresentationController?.delegate = self
        //        popoverPresentationController?.sourceView = changePassword
        //        popoverPresentationController?.sourceRect = changePassword.bounds
        popoverPresentationController?.permittedArrowDirections = UIPopoverArrowDirection(rawValue: 0)
        
        popoverPresentationController?.sourceView = self.view
        popoverPresentationController?.sourceRect = CGRect(x: Int(UIScreen.main.bounds.midX), y: Int(UIScreen.main.bounds.midY), width: 0, height: 0)
        
        let width = UIScreen.main.bounds.width
        let heigth = UIScreen.main.bounds.height
        
        updatePasswordPopOverVC.preferredContentSize = CGSize(width: width, height: heigth / 2)
        
        present(updatePasswordPopOverVC, animated: true, completion: nil)
    }
    
    
    func removePassword(folderUrl: Content){
        
        showCustomAlertVC(for: folderUrl, titleLabel: "Remove Password", warningLabel: "Wrong password", placeholder: "Enter your password", mode: .remove)
    }
    
    func deleteFolderFromDirectory(path: Content){
        do {
            MBProgressHUD.showAdded(to: self.view, animated: true)
            // Now get the directory path
            let folderPath = path.path.path

            try FileManager.default.removeItem(atPath: folderPath)
            if path.path.pathExtension == "" || path.path.pathExtension == "encf"{
                totalFolders -= 1
            
                let name = "\(self.folderUrl!.lastPathComponent)_\(path.path.lastPathComponent)"
                let password = CalciVaultGlobalFunctions.shared.getPassword(userName: name)
                if path.isProtected || !password.isEmpty{
                    CalciVaultGlobalFunctions.shared.deletePassword(username: name)
                }
            }
            print("After delete folder/folders or encrypted folder total folders are \(totalFolders)")
            print("Folder deleted successfully at path: \(folderPath)")
            
            self.loadFolders()
            
        } catch {
            print("Error deleting folder: \(error.localizedDescription)")
        }
    }
    
    
    func deleteFolder(atPath folderUrl: Content) {
        if folderUrl.isProtected{
            showCustomAlertVC(for: folderUrl, titleLabel: "Delete \(folderUrl.path.lastPathComponent) Folder", warningLabel: "Wrong password", placeholder: "Enter your password", mode: .deleteFolder)
        }
        else{
            if folderUrl.path.pathExtension == "encf"{
                let userName = "\(self.folderUrl!.lastPathComponent)_\(folderUrl.path.lastPathComponent)"
                let password = CalciVaultGlobalFunctions.shared.getPassword(userName: userName)
                if !password.isEmpty{
                    showCustomAlertVC(for: folderUrl, titleLabel: "Delete \(folderUrl.path.deletingPathExtension().lastPathComponent) encrypted folder", warningLabel: "Wrong password", placeholder: "Enter your password", mode: .deleteFolder)
                }
                else{
                    deleteFolderFromDirectory(path: folderUrl)
                }
            }
            else{
                deleteFolderFromDirectory(path: folderUrl)
            }
 
        }
    }
    
    
    
    //Show the alert message if image already exists at document directory
    func showAlertMessage(title: String, message: String) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: "OK", style: .default, handler: nil)
        alertController.addAction(okAction)
        present(alertController, animated: true, completion: nil)
    }

    
    func moveFolderToDocumentDirectory(from sourceURL: URL, to destinationURL: URL) {
        let destinationFolderURL = copyFolderItems(at: sourceURL, to: destinationURL)
        moveItemAtSourceToDestination(at: sourceURL, to: destinationFolderURL)
    }
    
    
    func copyFolderItems(at sourceURL: URL, to destinationURL: URL) -> URL{
        let folderName = sourceURL.lastPathComponent
        var copyFolderUrl = destinationURL.appendingPathComponent(folderName)
        
        // Get a unique path to avoid conflicts
        copyFolderUrl = getUniquePath(at: copyFolderUrl)
        
        return copyFolderUrl
    }
    
    
    // Function to save the selected file to the document directory
    func saveFileToDocumentDirectory(_ fileURL: URL) {
        guard let documentsDirectory = folderUrl else { return }
        let path = documentsDirectory.appendingPathComponent(fileURL.lastPathComponent)
        
        let destinationURL = getUniquePath(at: path)
        
        do {
            // Copy the folder to the new location with the unique name
            try FileManager.default.copyItem(at: fileURL, to: destinationURL)
            loadFolders()
            scrollToItem(itemUrl: destinationURL, slash: .empty)
        } catch {
            print("Error duplicating folder: \(error.localizedDescription)")
        }
        
    }
    
    
    func createNewFolder(folderName: String){
        // Get the URL for the app's documents directory
        guard let documentsDirectory = self.folderUrl else {
            print("Documents directory not found.")
            return
        }
        
        // Create a URL for the new folder
        let newFolderURL = documentsDirectory.appendingPathComponent(folderName)
//        let uniqueFolderURL = getUniquePath(at: newFolderURL)
        
        do {
            // Create the new folder with the unique name
            try FileManager.default.createDirectory(at: newFolderURL, withIntermediateDirectories: true, attributes: nil)
            totalFolders += 1
            // Reload the data
            loadFolders()
            scrollToItem(itemUrl: newFolderURL, slash: .yes)
        } catch {
            print("Error creating folder: \(error.localizedDescription)")
        }
    }
    
    func appendSlash(item: URL) -> URL{
        var newFolderURL = item
        var urlString = item.absoluteString
        urlString.append("/")
        newFolderURL = URL(string: urlString)!
        
        return newFolderURL
    }
    
    func removeSlash(item: URL) -> URL{
        var newFolderURL = item
        var urlString = item.absoluteString
        urlString.removeLast()
        newFolderURL = URL(string: urlString)!
        
        return newFolderURL
    }
    
    func scrollToItem(itemUrl: URL, slash: urlSlash){
        var newFolderURL = itemUrl
        
        switch slash {
        case .yes:
            newFolderURL = appendSlash(item: newFolderURL)
            
        case .not:
            newFolderURL = removeSlash(item: newFolderURL)
            
        case .empty:
            newFolderURL = itemUrl
        }
        
        var count = 0
        do{
            let contents = try FileManager.default.contentsOfDirectory(atPath: folderUrl!.path)
            count = contents.count
        }
        catch{
            print(error)
        }
        
        let index = self.folders.firstIndex(where: { $0.path == newFolderURL })
        var indexPath = IndexPath(item: index!, section: 0)
        if let index = index{
            if count <= 1{
                indexPath = IndexPath(item: index - 1, section: 0)
            }
            
            scrollToAndHighlightItem(at: indexPath, highlightDuration: 2.0)
        }
    }
    
    
    func filesCounter() -> Int{
        // Get contents of the documents directory
        var folderCount = 0
        do{
            let directoryContents = try FileManager.default.contentsOfDirectory(at: self.folderUrl!, includingPropertiesForKeys: nil, options: [])
            
            
            _ = directoryContents.filter { url in
                var isDirectory: ObjCBool = false
                FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory)
                if isDirectory.boolValue {
                    folderCount += 1
                    return true
                }
                return false
            }
        }
        catch{
            print("Error \(error)")
        }
        return folderCount
    }
    
    func verifyOtpVC(phoneNumber: String, path: Content){
        guard let otpVerificationPopOver = self.storyboard?.instantiateViewController(identifier: "otpvarificationVC") as? OTPVarificationViewController else {
            return
        }
        otpVerificationPopOver.OTPVarificationDelegate = self
        otpVerificationPopOver.mobileNumber = phoneNumber
        otpVerificationPopOver.isForgotPassword = true
        otpVerificationPopOver.path = path
        otpVerificationPopOver.modalPresentationStyle = .popover
        
        let popoverPresentationController = otpVerificationPopOver.popoverPresentationController
        popoverPresentationController?.delegate = self
        
        popoverPresentationController?.permittedArrowDirections = UIPopoverArrowDirection(rawValue: 0)
        
        popoverPresentationController?.sourceView = self.view
        popoverPresentationController?.sourceRect = CGRect(x: Int(UIScreen.main.bounds.midX), y: Int(UIScreen.main.bounds.midY), width: 0, height: 0)
        
        let width = UIScreen.main.bounds.width
        _ = UIScreen.main.bounds.height
        
        otpVerificationPopOver.preferredContentSize = CGSize(width: width, height: 375)
        
        present(otpVerificationPopOver, animated: true)
    }
    
    
    //MARK: - PopOverViewControllerDelegate UDF Methods
    func newFolderInterface(){
        guard let newFolderPopover = storyboard?.instantiateViewController(identifier: "customAlertVC") as? CustomAlertViewController else{
            return
        }
        
        newFolderPopover.delegate = self
        newFolderPopover.textFieldPlaceholder = "Enter your folder name"
        newFolderPopover.titleLbl = "Create Folder"
        newFolderPopover.warningLbl = "Choose another name, this name already exists."
        newFolderPopover.directoryUrl = self.folderUrl
        
        newFolderPopover.mode = .newFolder
        
        newFolderPopover.modalPresentationStyle = .popover
        
        let newFolderPopoverPresentationVC = newFolderPopover.popoverPresentationController
        newFolderPopoverPresentationVC?.delegate = self
        
        newFolderPopoverPresentationVC?.permittedArrowDirections = UIPopoverArrowDirection(rawValue: 0)
        
        newFolderPopoverPresentationVC?.sourceView = self.view
        newFolderPopoverPresentationVC?.sourceRect = CGRect(x: Int(UIScreen.main.bounds.midX), y: Int(UIScreen.main.bounds.midY), width: 0, height: 0)
        
        let width = UIScreen.main.bounds.width
        _ = UIScreen.main.bounds.height
        
        newFolderPopover.preferredContentSize = CGSize(width: width, height: 220)
        
        present(newFolderPopover, animated: true, completion: nil)
    }
    
    
    
    //MARK: - Encryption and Decryption for Directories and Files Methods
    func encryptDirectory(path: Content){
        self.key =  CalciVaultGlobalFunctions.shared.getSymmetricKeyFromKeychain(forKey: "encryptionKey")
        MBProgressHUD.showAdded(to: self.view, animated: true)
        if path.path.pathExtension != ""{
            saveEncryptedDataToDirectory(fileURL: path.path, key: key!)
        }
        else{
            convertDirectoryToZipFile(sourceURL: path.path, fileKey: key!)
        }
        
        self.key = nil
    }
    
    func decryptDirectory(path: Content){
        self.key =  CalciVaultGlobalFunctions.shared.getSymmetricKeyFromKeychain(forKey: "encryptionKey")
        if path.path.pathExtension == "enci"{
            MBProgressHUD.showAdded(to: self.view, animated: true)
            decryptedFileUrlFromDirectory(encryptedFileURL: path.path, key: key!)
        }
        else{
            decryptZipFileAndExtractZipFile(sourceURL: path.path, fileKey: key!)
        }
        self.key = nil
    }
    
    
    
    func encryptFile(at fileURL: URL, using key: SymmetricKey) throws -> Data {
        let fileData = try Data(contentsOf: fileURL)
        let sealedBox = try AES.GCM.seal(fileData, using: key)
        return sealedBox.combined!
    }
    
    func saveEncryptedDataToDirectory(fileURL: URL, key: SymmetricKey){
        do {
            let encryptedData = try encryptFile(at: fileURL, using: key)
    
            let addPathExt = fileURL.appendingPathExtension("enci")
            // Overwrite the original file with the encrypted data
            try encryptedData.write(to: addPathExt)
           try FileManager.default.removeItem(at: fileURL)
            loadFolders()
            scrollToItem(itemUrl: addPathExt, slash: .empty)
        } catch {
            print("Error encrypting file: \(error)")
        }
    }
    
    func decryptFile(at fileURL: URL, using key: SymmetricKey) throws -> Data? {
        do{
            let encryptedData = try Data(contentsOf: fileURL)
            let sealedBox = try AES.GCM.SealedBox(combined: encryptedData)
            let decryptedData = try AES.GCM.open(sealedBox, using: key)
            return decryptedData
        }
        catch{
            print(error)
        }
        return nil
    }
    
    func decryptedFileUrlFromDirectory(encryptedFileURL: URL, key: SymmetricKey){
        do {
            
            if let decryptedData = try decryptFile(at: encryptedFileURL, using: key){
                // Save decrypted data to a file
                
                let changePathExt = encryptedFileURL.deletingPathExtension()
                
                try decryptedData.write(to:changePathExt)
                try FileManager.default.removeItem(at: encryptedFileURL)
                loadFolders()
                scrollToItem(itemUrl: changePathExt, slash: .empty)
            }
            
        } catch {
            print("Error decrypting file: \(error)")
        }
    }
    
    //Compressing the Directory
    func createZipFileAndEncrypt(from sourceURL: URL, key: SymmetricKey) throws {
        let fileManager = FileManager.default
        _ = sourceURL.lastPathComponent
        let destinationURL = sourceURL.appendingPathExtension("encf")
        let userName = "\(self.folderUrl!.lastPathComponent)_\(sourceURL.lastPathComponent)"
        let password = CalciVaultGlobalFunctions.shared.getPassword(userName: userName)
        
        do{
            
            try fileManager.zipItem(at: sourceURL, to: destinationURL)
            
            try fileManager.removeItem(at: sourceURL)
            
//            saveEncryptedDataToDirectory(fileURL: destinationURL, key: key)
            let encryptedData = try encryptFile(at: destinationURL, using: key)
           
            // Overwrite the original file with the encrypted data
            try encryptedData.write(to: destinationURL)
            let name = "\(self.folderUrl!.lastPathComponent)_\(destinationURL.lastPathComponent)"
            CalciVaultGlobalFunctions.shared.savePassword(userName: name, password: password)
            CalciVaultGlobalFunctions.shared.deletePassword(username: userName)
            loadFolders()
            scrollToItem(itemUrl: destinationURL, slash: .not)
        }
        catch{
            print("\(error)")
        }
    }
    
    func convertDirectoryToZipFile(sourceURL: URL, fileKey: SymmetricKey){
        do {
            try createZipFileAndEncrypt(from: sourceURL, key: fileKey)
            print("Zip file created successfully")
        } catch {
            print("Failed to create zip file: \(error)")
        }
    }
    
    
    func decryptZipFileAndExtractZipFile(sourceURL: URL, fileKey: SymmetricKey){
        MBProgressHUD.showAdded(to: self.view, animated: true)
        let fileManager = FileManager.default
//      let fileName = sourceURL.deletingPathExtension().lastPathComponent
        let destinationURL = sourceURL.deletingLastPathComponent()
        let name = sourceURL.deletingPathExtension().lastPathComponent
        let userName = "\(self.folderUrl!.lastPathComponent)_\(sourceURL.lastPathComponent)"
        let password = CalciVaultGlobalFunctions.shared.getPassword(userName: userName)
        CalciVaultGlobalFunctions.shared.deletePassword(username: userName)
        
                do {
        
                    if let decryptedData = try decryptFile(at: sourceURL, using: fileKey){
                        // Save decrypted data to a file
                        try decryptedData.write(to: sourceURL)
        
        
                         try fileManager.unzipItem(at: sourceURL, to: destinationURL)
                        let url = sourceURL.deletingPathExtension()
                        try fileManager.removeItem(at: sourceURL)
                        let userName = "\(self.folderUrl!.lastPathComponent)_\(name)"
                        CalciVaultGlobalFunctions.shared.savePassword(userName: userName, password: password)
                        loadFolders()
                        scrollToItem(itemUrl: url, slash: .yes)
                    }
                } catch {
                    print("Error decrypting file: \(error)")
                }

}
    
    func showCustomAlertViewController(for path: Content, titleLabel: String, warningLabel: String, placeholder: String, mode: TypeOfAlert, completion: @escaping (Bool) -> Void) {
        guard let renamePopover = storyboard?.instantiateViewController(identifier: "customAlertVC") as? CustomAlertViewController else {
            completion(false)
            return
        }
        
        renamePopover.delegate = self
        renamePopover.titleLbl = titleLabel
        renamePopover.textFieldPlaceholder = placeholder
        renamePopover.warningLbl = warningLabel
        renamePopover.directoryUrl = self.folderUrl!
        renamePopover.directoryContents = path
        
        renamePopover.mode = mode
        renamePopover.isMultipleSection = true
        renamePopover.completionHandler = completion  // Pass the completion handler
        
        renamePopover.modalPresentationStyle = .popover
        
        let renamePopoverPresentationVC = renamePopover.popoverPresentationController
        renamePopoverPresentationVC?.delegate = self
        renamePopoverPresentationVC?.permittedArrowDirections = UIPopoverArrowDirection(rawValue: 0)
        renamePopoverPresentationVC?.sourceView = self.view
        renamePopoverPresentationVC?.sourceRect = CGRect(x: Int(UIScreen.main.bounds.midX), y: Int(UIScreen.main.bounds.midY), width: 0, height: 0)
        
        renamePopover.preferredContentSize = CGSize(width: UIScreen.main.bounds.width, height: 220)
        
        present(renamePopover, animated: true, completion: nil)
    }

    //MARK: - UiTabBarDelegate UDF Methods
    func deleteMultipleItemsFromPath(path: [Content]) async {
        for directory in path {
            if directory.isProtected {
                await withCheckedContinuation { continuation in
                    showCustomAlertViewController(
                        for: directory,
                        titleLabel: "Do you want to delete \(directory.path.lastPathComponent) folder?",
                        warningLabel: "Wrong password",
                        placeholder: "Enter your password",
                        mode: .deleteFolder
                    ) { success in
                        if success {
                            self.deleteFolderFromDirectory(path: directory)
                        }
                        continuation.resume()
                    }
                }
            } else {
                self.deleteFolderFromDirectory(path: directory)
            }
        }
        barButtonType = .normal
        appState = .none
        if appState == .none {
            tabBar.isHidden = true
            collectionViewBottomConstraint.constant = 0
            self.view.layoutIfNeeded()
        }
        
        navigationBarButtonItems()
        collectionView.reloadData()
        
    }

    
    func copyMultipleItemsFromPathToAnotherPath(path: [Content]) async {
        for directory in path {
            if directory.isProtected {
                await withCheckedContinuation { continuation in
                    showCustomAlertViewController(
                        for: directory,
                        titleLabel: "Do you want to copy of \(directory.path.lastPathComponent) Folder?",
                        warningLabel: "Wrong password",
                        placeholder: "Enter your password",
                        mode: .copyProtectedFolder
                    ) { success in
                        if success {
                            self.selectedItems.append(directory)
                        }
                        continuation.resume()
                    }
                }
            } else {
                self.selectedItems.append(directory)
            }
        }
        
        barButtonType = .paste
        selectedMultipleItemsType = .true
        navigationBarButtonItems()
        
        appState = .none
        if appState == .none {
            tabBar.isHidden = true
            collectionViewBottomConstraint.constant = 0
            self.view.layoutIfNeeded()
        }
        
        collectionView.reloadData()
    }
    
    
    func createDuplicateMultipleItemsFromPath(path: [Content]) async {
        for directory in path {
            if directory.isProtected {
                await withCheckedContinuation { continuation in
                    showCustomAlertViewController(
                        for: directory,
                        titleLabel: "Do you want to duplicate the \(directory.path.lastPathComponent) folder?",
                        warningLabel: "Wrong password",
                        placeholder: "Enter your password",
                        mode: .duplicate
                    ) { success in
                        if success {
                            self.duplicateFolder(path: directory)
                        }
                        continuation.resume()
                    }
                }
            } else {
                self.duplicateFolder(path: directory)
            }
        }
        barButtonType = .normal
        appState = .none
        if appState == .none {
            tabBar.isHidden = true
            collectionViewBottomConstraint.constant = 0
            self.view.layoutIfNeeded()
        }
        
        navigationBarButtonItems()
        collectionView.reloadData()
        
    }

    func moveMultipleItemsFromPathToAnotherPath(path: [Content]) async {
        for directory in path {
            if directory.isProtected {
                await withCheckedContinuation { continuation in
                    showCustomAlertViewController(
                        for: directory,
                        titleLabel: "Do you want to move of \(directory.path.lastPathComponent) Folder?",
                        warningLabel: "Wrong password",
                        placeholder: "Enter your password",
                        mode: .moveProtectedFolder
                    ) { success in
                        if success {
                            self.selectedItems.append(directory)
                        }
                        continuation.resume()
                    }
                }
            } else {
                self.selectedItems.append(directory)
            }
        }
        
        barButtonType = .move
        selectedMultipleItemsType = .true
        navigationBarButtonItems()
        
        appState = .none
        if appState == .none {
            tabBar.isHidden = true
            collectionViewBottomConstraint.constant = 0
            self.view.layoutIfNeeded()
        }

        collectionView.reloadData()
    }
    
    
    func shareMultipleItemsFromPathToAnotherPath(path: [Content]) async {
        var selectedItemsUrlList: [URL] = []
        for directory in path {
            if directory.isProtected {
                await withCheckedContinuation { continuation in
                    showCustomAlertViewController(
                        for: directory,
                        titleLabel: "Do you want to share \(directory.path.lastPathComponent) Folder?",
                        warningLabel: "Wrong password",
                        placeholder: "Enter your password",
                        mode: .share
                    ) { success in
                        if success {
                            selectedItemsUrlList.append(directory.path)
                        }
                        continuation.resume()
                    }
                }
            } else {
                selectedItemsUrlList.append(directory.path)
            }
        }
        
        
        shareFiles(itemUrl: selectedItemsUrlList)
        barButtonType = .normal
        navigationBarButtonItems()
        appState = .none
        if appState == .none {
            tabBar.isHidden = true
            collectionViewBottomConstraint.constant = 0
            self.view.layoutIfNeeded()
        }
        collectionView.reloadData()
    }
    
    
    
    
    

    //MARK: - @Objc Functions
    @objc func backBarButton(sender: UIBarButtonItem){
        guard self.navigationController?.viewControllers.count ?? 1 > 1 else {
            dismiss(animated: true)
            return
        }
        self.delegate!.updatePopoverButtonsValue(actionButtonData: actionButtonData!)
        if self.barButtonType == .move || self.barButtonType == .paste{
            let buttonTypeToPass: BarButtonType = self.barButtonType == .move ? .move : .paste
            delegate?.barButtonTypes(buttonType: buttonTypeToPass)
            delegate?.updateSourceUrl(sourceUrl: self.sourceUrlPath ?? URL(string: "Users/zencolor/Library/Developer/CoreSimulator/Devices/1DAD2174-98D4-4AAC-8A2F-0066C4A5093E/data/Containers/Data/Application/6151D86C-2F9B-431D-8A16-F1374C292CBA/Documents")! , userName: self.userName!, selectedItems: self.selectedItems, multipleSelectionType: selectedMultipleItemsType, totalFolders: totalFolders)
            if self.navigationController?.viewControllers.count == 2{
                self.delegate?.addCancelButton()
            }
        }
        else if self.barButtonType == .normal{
            delegate?.barButtonTypes(buttonType: .normal)
            delegate?.updateMultipleSelectionType(type: selectedMultipleItemsType, selctedtItems: [], totalFolders: totalFolders)
            delegate?.updateCollectionView()
        }
        loadFolders()
        self.navigationController?.popViewController(animated: true)
        
    }

    
    @objc func gearButton(sender: UIBarButtonItem){
        guard let popOverVC = storyboard?.instantiateViewController(withIdentifier: "popovervc") as? PopOverViewController else {
            return
        }
        
        popOverVC.modalPresentationStyle = .popover
        popOverVC.delegate = self 
        popOverVC.folderUrl = folderUrl
        popOverVC.totalFolder = totalFolders
        popOverVC.isSubscribed = isSubscribe
        
        let popoverPresentationController = popOverVC.popoverPresentationController
        popoverPresentationController?.delegate = self
        popoverPresentationController?.barButtonItem = sender
        
        present(popOverVC, animated: true, completion: nil)
    }
    
    // Gesture Recognizer
    @objc func handleLongPress(_ gestureRecognizer: UILongPressGestureRecognizer) {
        if gestureRecognizer.state == .began {
            if appState == .none{
                let point = gestureRecognizer.location(in: collectionView)
                if let indexPath = collectionView.indexPathForItem(at: point) {
                    // Get the folder URL
                    let folderURL = displayedFolders[indexPath.item]
                    
                    guard let longPressPopOverVC = storyboard?.instantiateViewController(withIdentifier: "longPressPopOverVC") as? longPressPopOverViewController else {
                        return
                    }
                    
                    longPressPopOverVC.folderUrl = folderURL
                    
                    longPressPopOverVC.modalPresentationStyle = .popover
                    longPressPopOverVC.delegate = self
                    
                    let longPressPopoverPresentationController = longPressPopOverVC.popoverPresentationController
                    longPressPopoverPresentationController?.delegate = self
                    
                    // Specify the source view for the popover presentation
                    longPressPopoverPresentationController?.sourceView = collectionView
                    longPressPopoverPresentationController?.sourceRect = collectionView.cellForItem(at: indexPath)?.frame ?? CGRect.zero
                    
                    present(longPressPopOverVC, animated: true, completion: nil)
                }
            }
        }
    }
    
    @objc func moveButtonTapped(_ sender: UIBarButtonItem) {
        MBProgressHUD.showAdded(to: self.view, animated: true)
        if selectedMultipleItemsType == .true{
            for path in selectedItems{
                moveFolderToDocumentDirectory(from: path.path, to: folderUrl!)
            }
        }
        else{
            moveFolderToDocumentDirectory(from: sourceUrlPath!, to: folderUrl!)
        }
        
        MBProgressHUD.hide(for: self.view, animated: false)
        selectedMultipleItemsType = .false
        selectedItems = []
        barButtonType = .normal
        navigationBarButtonItems()
    }
    
    
    @objc func pastebarButton(_ sender: UIBarButtonItem){
        MBProgressHUD.showAdded(to: self.view, animated: true)
        if selectedMultipleItemsType == .true{
            for path in selectedItems{
                let copyFolderUrl = copyFolderItems(at: path.path, to: folderUrl!)
                copyItemSourceToDestination(at: path.path, to: copyFolderUrl)
            }
//            MBProgressHUD.hide(for: self.view, animated: true)
        }
        else{
            let copyFolderUrl = copyFolderItems(at: sourceUrlPath!, to: folderUrl!)
            copyItemSourceToDestination(at: sourceUrlPath!, to: copyFolderUrl)
        }
        
        selectedMultipleItemsType = .false
        selectedItems = []
        barButtonType = .normal
        navigationBarButtonItems()
    }
    
    @objc func cancelBarButton(_ sender: UIBarButtonItem){
        barButtonType = .normal
        selectedMultipleItemsType = .false
        navigationBarButtonItems()
    }
    
    @objc func doneBarButton(_ sender: UIBarButtonItem){
        barButtonType = .normal
        selectedMultipleItemsType = .false
        selectedItems = []
        appState = .none
        if appState == .none{
            tabBar.isHidden = true
            collectionViewBottomConstraint.constant = 0
            self.view.layoutIfNeeded()

        }
        navigationBarButtonItems()
        collectionView.reloadData()
       
    }
    
}




//MARK: - PopOverViewControllerDelegate Methods
extension FilesViewController: PopOverViewControllerDelegate {
    func selectMultipleItems() {
        barButtonType = .done
        navigationBarButtonItems()
        appState = .selected
        
        if appState == .selected {
            tabBar.isHidden = false
            tabBar.isUserInteractionEnabled = false
            tabBar.selectedItem = .none
            collectionViewBottomConstraint.constant = 45
            self.view.layoutIfNeeded()
        }
        collectionView.reloadData()
        print("select button pressed.")
    }
    
    func unlockPremium() {
        self.inAppPurchaseDetails()
    }
    
    func updateCollectionViewData() {
        MBProgressHUD.showAdded(to: self.view, animated: true)
        actionButtonData = CalciVaultGlobalFunctions.shared.actionButtonData
        loadFolders()
    }
    
    func addFilesFromPhoneGallery() {
        let total = countImagesAndVideos(atPath: folderUrl!.path)
        if !isSubscribe{
            if total < 5{
                var configuration = PHPickerConfiguration()
                // Allows the user to select multiple items.
                var imageSelectionNumber = 5 - total
                configuration.selectionLimit = imageSelectionNumber
                
                //Allows the selection of both images and videos.
                configuration.filter = PHPickerFilter.any(of: [.images, .videos])
                
                //Creates a new picker view controller with the above configuration
                let picker = PHPickerViewController(configuration: configuration)
                picker.delegate = self
                present(picker, animated: true, completion: nil)
            }
            else{
                unlockPremium()
            }
        }
        else{
            var configuration = PHPickerConfiguration()
            // Allows the user to select multiple items.
            configuration.selectionLimit = 0
            
            //Allows the selection of both images and videos.
            configuration.filter = PHPickerFilter.any(of: [.images, .videos])
            
            //Creates a new picker view controller with the above configuration
            let picker = PHPickerViewController(configuration: configuration)
            picker.delegate = self
            present(picker, animated: true, completion: nil)
        }
        
    }


    func didTapNewFolder() {
        newFolderInterface()
    }
    
    
    func didTapChangePassword() {
        guard let updatePasswordPopOverVC = storyboard?.instantiateViewController(withIdentifier: "updatePasswordVC") as? UpdatePasswordPopOverVC else {
            return
        }
        
        updatePasswordPopOverVC.delegate = self
        updatePasswordPopOverVC.modalPresentationStyle = .popover
        
        let popoverPresentationController = updatePasswordPopOverVC.popoverPresentationController
        popoverPresentationController?.delegate = self
        popoverPresentationController?.permittedArrowDirections = UIPopoverArrowDirection(rawValue: 0)
        
        popoverPresentationController?.sourceView = self.view
        popoverPresentationController?.sourceRect = CGRect(x: Int(UIScreen.main.bounds.midX), y: Int(UIScreen.main.bounds.midY), width: 0, height: 0)
        
        let width = UIScreen.main.bounds.width
        let heigth = UIScreen.main.bounds.height
        
        updatePasswordPopOverVC.preferredContentSize = CGSize(width: width, height: heigth / 2)
        
        present(updatePasswordPopOverVC, animated: true, completion: nil)
    }
}


//MARK: - PHPickerViewControllerDelegate Methods
extension FilesViewController: PHPickerViewControllerDelegate{
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        dismiss(animated: true, completion: nil)
        
        // Check if any results were selected
        guard !results.isEmpty else {
            return
        }
        
        for result in results {
            MBProgressHUD.showAdded(to: self.view, animated: true)
            let provider = result.itemProvider
            if provider.hasItemConformingToTypeIdentifier(UTType.jpeg.identifier) {
                provider.loadFileRepresentation(forTypeIdentifier: UTType.jpeg.identifier) { (url, error) in
                    if error != nil {
                        return
                    }
                    
                    if let imageURL = url {
                        self.saveFileToDocumentDirectory(imageURL)
                    }
                }
            } else if provider.hasItemConformingToTypeIdentifier(UTType.png.identifier) {
                provider.loadFileRepresentation(forTypeIdentifier: UTType.png.identifier) { (url, error) in
                    if error != nil {
                        return
                    }
                    
                    if let imageURL = url {
                        self.saveFileToDocumentDirectory(imageURL)
                    }
                }
            } else if provider.hasItemConformingToTypeIdentifier(UTType.movie.identifier) {
                provider.loadFileRepresentation(forTypeIdentifier: UTType.movie.identifier) { (url, error) in
                    if error != nil {
                        return
                    }
                    
                    if let videoURL = url {
                        self.saveFileToDocumentDirectory(videoURL)
                    }
                }
            }
        }
        
    }
}

//MARK: - UIPopoverPresentationControllerDelegate Method
extension FilesViewController: UIPopoverPresentationControllerDelegate {
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return .none
    }
}


//MARK: - UICollectionViewDataSource Methods
extension FilesViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return displayedFolders.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "FolderCell", for: indexPath) as? FolderCell else {
            fatalError("Unable to dequeue FolderCell")
        }
    
        let filePathUrl = displayedFolders[indexPath.item]
        cell.state = appState
        cell.configure(fileDetails: filePathUrl)
        
        return cell
    }
}


//MARK: - UICollectionViewDelegate Methods
extension FilesViewController: UICollectionViewDelegate{
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if !isSubscribe{
//            showAdd { [weak self] in
//                guard let self = self else { return }
                if self.appState == .selected {
                    let cell = collectionView.cellForItem(at: indexPath) as? FolderCell
                    cell?.isSelected = true
                    tabBar.isUserInteractionEnabled = true
                    
                }
                
                else {
                    showAdd { [weak self] in
                        guard let self = self else { return }
                    let selectedItemURL = displayedFolders[indexPath.item]
                    switch selectedItemURL.type{
                    case .folder:
                        didSelectFolder(urlContent: selectedItemURL)
                        
                    case .image(_):
                        didSelectImageOrVideo(urlContent: selectedItemURL, indexPath: indexPath)
                        
                    case .video(_):
                        didSelectImageOrVideo(urlContent: selectedItemURL, indexPath: indexPath)
                        
                    case .enci:
                        showAlertMessage(title: "Warning", message: "This image cannot be opened because it is encrypted.")
                    }
                }
            }
        }
        else{
            if self.appState == .selected {
                let cell = collectionView.cellForItem(at: indexPath) as? FolderCell
                cell?.isSelected = true
                tabBar.isUserInteractionEnabled = true
                
            }
            
            else {
                let selectedItemURL = displayedFolders[indexPath.item]
                switch selectedItemURL.type{
                case .folder:
                    didSelectFolder(urlContent: selectedItemURL)
                    
                case .image(_):
                    didSelectImageOrVideo(urlContent: selectedItemURL, indexPath: indexPath)
                    
                case .video(_):
                    didSelectImageOrVideo(urlContent: selectedItemURL, indexPath: indexPath)
                    
                case .enci:
                    showAlertMessage(title: "Warning", message: "This image cannot be opened because it is encrypted.")
                }
            }
        }
        
    }
    
    func collectionView(_ collectionView: UICollectionView, didDeselectItemAt indexPath: IndexPath) {
        if appState == .selected {
            let cell = collectionView.cellForItem(at: indexPath) as? FolderCell
            cell?.isSelected = false
            if collectionView.indexPathsForSelectedItems!.count == 0{
                tabBar.isUserInteractionEnabled = false
                tabBar.selectedItem = .none
            }
        }
    }
    
    
    func scrollToAndHighlightItem(at indexPath: IndexPath, highlightDuration: TimeInterval) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.collectionView.scrollToItem(at: indexPath, at: .centeredVertically, animated: true)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { // Wait for scrolling to finish
                
                if let cell = self.collectionView.cellForItem(at: indexPath) {
                    UIView.animate(withDuration: 0.5) {
                        cell.layer.borderColor = UIColor(red: 255, green: 0, blue: 0, alpha: 1.0).cgColor
                        cell.layer.cornerRadius = 5
                        cell.backgroundColor = UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha:0.3)
                    }
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + highlightDuration) {
                        UIView.animate(withDuration: 0.5) {
                            cell.layer.borderColor = UIColor.white.cgColor
                            cell.layer.cornerRadius = 0
                            cell.backgroundColor = UIColor.white // Original color
                        }
                    }
                }
            }
        }
    }
}



//MARK: - UICollectoinViewDelegateFlowLayout Methods
extension FilesViewController: UICollectionViewDelegateFlowLayout{
    // How many images / item in a cell
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // Get collectoin view width
        let cellWidth  = collectionView.bounds.width
        let cellHeight = collectionView.bounds.height
        // How many images in a cell
        return CGSize(width: cellWidth / 4 - 10, height: cellHeight / 4 - 30)
    }
    
    // How many space between folders in a cell
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    // How many space in a section
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 30
    }
    
    // Set the margins of the section
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 2, left: 5, bottom: 2, right: 5)
    }
}

//MARK: - UISearchBarDelegate Methods
extension FilesViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        filterAndReloadData(searchQuery: searchText)
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = nil
        searchBar.resignFirstResponder()
        filterAndReloadData(searchQuery: nil)
    }
    
   
}



//MARK: - LongPressPopOverVCDelegate Methods
extension FilesViewController: LongPressPopOverVCDelegate{
    
    func handleLongPressPopOverButtonAction(button: PopOverButtons, path: Content) {
        self.userName = "\(self.folderUrl!.lastPathComponent)_\(path.path.lastPathComponent)"
        
        switch button {
        case .rename:
            renameFolder(path: path)
        
        case .copy:
            isCopiedFolderProtected(path: path)
            
        case .duplicate:
            protectedFolderClone(path: path)
        
        case .move:
            isMovedFolderProtected(path: path)
            
        case .delete:
            deleteFolder(atPath: path)
            
        case .encrypt:
            encryptDirectory(path: path)
            
        case .decrypt:
           decryptDirectory(path: path)
           
        case .create:
            createPassword(folderPath: path, isForgot: false)
            
        case .update:
            updatePassword(folderPath: path)
            
        case .remove:
            removePassword(folderUrl: path)
        
        case .share:
            isProtectShareFolder(path: path)
        }
    }
    
}


//MARK: - UpdatePasswordPopOverVC delegate methods
extension FilesViewController: UpdatePasswordDelegate{
    func passwordUpdateAlertMessage(title: String, message: String) {
        self.showAlertMessage(title: title, message: message)
    }
    
    
}



//MARK: - CustomAlertViewController delegate methods
extension FilesViewController: CustomAlertViewControllerDelegate{
    
    func forgotPassword(path: Content) {
        let phoneNumber = "+918118899389"
        CalciVaultGlobalFunctions.shared.sendOTPToMobileNumber(phoneNumber: phoneNumber) { success in
            DispatchQueue.main.async {
                if success {
                    self.verifyOtpVC(phoneNumber: phoneNumber, path: path)
                    print("OTP sent successfully.")
                    // Handle success (e.g., update UI, proceed to the next step)
                } else {
                    print("Failed to send OTP.")
                    // Handle failure (e.g., show an error message to the user)
                }
            }
        }
    }

    
    func renamefolder(folderUrl: Content, folderName: String, oldFolderName: String, name: String) {
        renameFolderName(atPath: folderUrl.path, newName: folderName)
        let password = CalciVaultGlobalFunctions.shared.getPassword(userName: oldFolderName)
        let isFolderProtected = folderUrl.isProtected
        if isFolderProtected == true{
            CalciVaultGlobalFunctions.shared.deletePassword(username: oldFolderName)
            CalciVaultGlobalFunctions.shared.savePassword(userName: name, password: password)
        }
    }
    
    func renameProtectedFolder(folderUrl: Content) {
        showCustomAlertVC(for: folderUrl, titleLabel: "Rename Folder", warningLabel: "Choose another name, this name already exists.", placeholder: folderUrl.path.lastPathComponent, mode: .rename)
    }
    
    func isCorrectPasswordEnterDirectory(folderUrl: Content) {
        guard let navigationController = self.navigationController,
              let fileVC = self.storyboard?.instantiateViewController(identifier: FILES_VIEW_CONTROLLER_IDENTIFIER) as? FilesViewController else {
            return
        }
        
        fileVC.sourceUrlPath = sourceUrlPath
        fileVC.userName = userName
        fileVC.selectedMultipleItemsType = selectedMultipleItemsType
        fileVC.selectedItems = selectedItems
        fileVC.delegate = self
        fileVC.barButtonType = barButtonType
        fileVC.folderUrl = folderUrl.path
        fileVC.title = folderUrl.path.lastPathComponent
        navigationController.pushViewController(fileVC, animated: true)
    }
    
    func deleteProtectedFolder(folderUrl: Content) {
        self.deleteFolderFromDirectory(path: folderUrl)
    }
    
    func protectedFolderDuplicate(path: Content) {
        self.duplicateFolder(path: path)
    }
    
    func copyProtectedFolder(path: Content) {
        copyFolder(path: path.path)
    }
    
    func moveProtectedFolder(path: Content) {
        moveFolder(path: path)
    }
    
    func shareProtectedFolder(path: Content) {
        shareFiles(itemUrl: [path.path])
    }
    
    func createNewFolder(NewFolderName: String) {
        MBProgressHUD.showAdded(to: self.view, animated: true)
        self.createNewFolder(folderName: NewFolderName)
    }
    
    
    func showUpdateMessage(title: String, message: String) {
        loadFolders()
        showAlertMessage(title: title, message: message)
    }
    
    
}

//MARK: - FolderPasswordViewControllerDelegate Method
extension FilesViewController: FolderPasswordViewControllerDelegate{
    func savePasswordUpdate(title: String, message: String) {
        loadFolders()
        self.showAlertMessage(title: title, message: message)
    }
    
}






//MARK: - BarButtonItems delegate methods
extension FilesViewController: BarButtonItems{
    func updateMultipleSelectionType(type: multipleItemsType, selctedtItems: [Content], totalFolders: Int) {
        self.totalFolders = totalFolders
        self.selectedItems = selctedtItems
        self.selectedMultipleItemsType = type
    }

    
    func updatePopoverButtonsValue(actionButtonData: ActionButtonData) {
        self.actionButtonData = actionButtonData
    }
    
    
    func addCancelButton() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancelBarButton(_:)))
    }
    
    
    func updateCollectionView() {
       loadFolders()
    }
    
    
    func updateSourceUrl(sourceUrl: URL, userName: String, selectedItems: [Content], multipleSelectionType: multipleItemsType, totalFolders: Int) {
        self.totalFolders = totalFolders
        self.sourceUrlPath = sourceUrl
        self.userName = userName
        self.selectedItems = selectedItems
        self.selectedMultipleItemsType = multipleSelectionType
    }
    
    func barButtonTypes(buttonType: BarButtonType) {
        barButtonType = buttonType
        navigationBarButtonItems()
    }
}


//MARK: - UITabBarDelegate Method
extension FilesViewController: UITabBarDelegate{
    func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        if collectionView.indexPathsForSelectedItems!.count >= 1{
            tabBar.isUserInteractionEnabled = true
        }
        else{
            tabBar.isUserInteractionEnabled = false
            tabBar.selectedItem = .none
        }
        
        let selectedDirectories = getSelectedDirectories()
        self.userName = self.folderUrl!.lastPathComponent
        switch item.tag{
        case 0:
            Task{
                await copyMultipleItemsFromPathToAnotherPath(path: selectedDirectories)
            }
            
        case 1:
            Task{
                await createDuplicateMultipleItemsFromPath(path: selectedDirectories)
            }
            
        case 2:
            Task{
                await moveMultipleItemsFromPathToAnotherPath(path: selectedDirectories)
            }
            
        case 3:
            Task {
                await deleteMultipleItemsFromPath(path: selectedDirectories)
            }
            
        case 4:
            Task{
                await shareMultipleItemsFromPathToAnotherPath(path: selectedDirectories)
            }
            
        default:
            break
        }
    }
}



//MARK: - OTPVarificationDelegate Method
extension FilesViewController: OTPVarificationVCDelegate{
    func dismissOTPVarificatinVC(path: Content) {
        createPassword(folderPath: path, isForgot: true)
    }
}



//MARK: - In-App Purchase SKProductsRequestDelegate and SKRequestDelegate Methods
extension FilesViewController: SKProductsRequestDelegate, SKRequestDelegate{
    // Delegate method to handle the response
    func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        let products = response.products
        // Handle the response here
        print("Received products: \(products)")
    }
    
    
    // Delegate method to handle errors
    func request(_ request: SKRequest, didFailWithError error: Error) {
        // Handle errors here
        print("Failed to load list of products: \(error.localizedDescription)")
    }
}




