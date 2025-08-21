//
//  PopOverViewController.swift
//  Clone-Calculator
//
//  Created by Zencolor on 23/04/24.
//

import UIKit
import Foundation
import MBProgressHUD
//MARK: - PopOverViewControllerDelegate Protocol
protocol PopOverViewControllerDelegate: AnyObject {
    func selectMultipleItems()
    func didTapNewFolder()
    func addFilesFromPhoneGallery()
    func didTapChangePassword()
    func updateCollectionViewData()
    func unlockPremium()
}

 
//MARK: - Structure of PopOverViewController Action Buttons
struct ActionButtons: Codable{
    let buttonName: ActionButtonNames
    var isCheckMarked: Bool
}

struct ActionButtonData: Codable {
    var settingButtons: [ActionButtonNames]
    var sortedButtons: [ActionButtons]
}


enum ActionButtonNames: String, Codable{
    case select = "Select"
    case folder = "New Folder"
    case files = "Add Files"
    case password = "Change Password"
    case premium = "Unlock Premium"
    case name = "Name"
    case kind = "Kind"
    case size = "Size"
}



//MARK: - PopOverViewController Class
class PopOverViewController: UIViewController {
    
    
    //MARK: - IBOutlet Declarations
    @IBOutlet var tableView: UITableView!
    
    
    //MARK: - Variable Declarations
    //Set the table view cell identifier
    var TABLE_VIEW_CELL_IDENTIFIER = "PopOverVCCell"
    // Get button data form calci vault singleton class
    var actionButtonData = CalciVaultGlobalFunctions.shared.actionButtonData
    var actionButtonDataCount = 0    // Create an object of PopOverViewControllerDelegate
    weak var delegate: PopOverViewControllerDelegate?
    var folderUrl: URL?
    let cellHeight = 46
    var totalFolder = 0
    var isSubscribed: Bool?
    var premiumIconImage = UIImage(named: "premiumIcon")
    
    
    //MARK: - Lifecycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        //Set the tabel view background color .white
        self.tableView.backgroundColor = UIColor.white
        self.tableView.dataSource = self
        self.tableView.delegate = self
        self.tableView.sectionHeaderHeight = 0
        self.tableView.sectionFooterHeight = 0
        self.tableView.estimatedSectionHeaderHeight = 0
        self.tableView.estimatedSectionFooterHeight = 0
        
        //Register the nib file in the table view
        self.tableView.register(UINib(nibName: "PopOverVCTableViewCell", bundle: nil), forCellReuseIdentifier: TABLE_VIEW_CELL_IDENTIFIER)
//        tableView.tableHeaderView?.backgroundColor = .systemGray
       
        do{
            let contentsAtUrl = try FileManager.default.contentsOfDirectory(atPath: folderUrl!.path)
            if contentsAtUrl.count <= 1{
                self.actionButtonData.settingButtons.removeAll(){$0 == .select}
            }
        }
        catch{
            print(error)
        }
        
        actionButtonDataCount = actionButtonData.settingButtons.count + actionButtonData.sortedButtons.count
        print(actionButtonDataCount)
        self.preferredContentSize = CGSize(width: 220, height: (actionButtonDataCount * cellHeight) + 25)
    }
    
    //MARK: - User Action Methods
    //Show an alertController for create new folder
    func createNewFolder() {
        dismiss(animated: true){
            self.delegate?.didTapNewFolder()
        }
    }
    
    func selectItems(){
        dismiss(animated: true)
        self.delegate?.selectMultipleItems()
    }
    
    //Update Password
    func changePassword(){
        dismiss(animated: true){
            self.delegate?.didTapChangePassword()
        }
    }
    
    func unlockPremium(){
        dismiss(animated: true){
            self.delegate?.unlockPremium()
        }
    }
    
    func addFilesPhoneGalleryToDocumentDirectory(){
        dismiss(animated: true){
            self.delegate?.addFilesFromPhoneGallery()
        }
    }
    
    func sortFilesBySizeWise(for buttonName: ActionButtonNames){
        selectedRowTrue(buttonName: buttonName)
        saveActionButtonData()
        dismiss(animated: true){
            self.delegate?.updateCollectionViewData()
        }
        
    }
    
    func sortFilesToKindWise(for buttonName: ActionButtonNames){
        selectedRowTrue(buttonName: buttonName)
        saveActionButtonData()
        dismiss(animated: true){
            self.delegate?.updateCollectionViewData()
        }
    }
    
    func sortFilesToNameWise(for buttonName: ActionButtonNames){
        selectedRowTrue(buttonName: buttonName)
        saveActionButtonData()
        dismiss(animated: true){
            self.delegate?.updateCollectionViewData()
        }
    }
    
    func selectedRowTrue(buttonName: ActionButtonNames){
        for index in actionButtonData.sortedButtons.indices {
            if actionButtonData.sortedButtons[index].buttonName == buttonName{
                actionButtonData.sortedButtons[index].isCheckMarked = true
            }
            else{
                actionButtonData.sortedButtons[index].isCheckMarked = false
            }
        }
        CalciVaultGlobalFunctions.shared.actionButtonData = actionButtonData
        CalciVaultGlobalFunctions.shared.removeDataFromUserDefaults(key: "SETTING_CHECKMARK")
        tableView.reloadData()
    }
    
    func saveActionButtonData() {
        let userDefaults = UserDefaults.standard
        let encoder = JSONEncoder()
        if let encodedData = try? encoder.encode(actionButtonData) {
            userDefaults.set(encodedData, forKey: "SETTING_CHECKMARK")
        }
    }
}


//MARK: - UIPopoverPresentationControllerDelegate Method
extension PopOverViewController: UIPopoverPresentationControllerDelegate {
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return .none
    }
}

//MARK: - UITableViewDataSource Methods
extension PopOverViewController: UITableViewDataSource{
    
    // Number of sections in the table view
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    // Number of rows in each section
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // Return the number of rows for the given section
        switch section {
        case 0:
            return actionButtonData.settingButtons.count
        case 1:
            return actionButtonData.sortedButtons.count
        default:
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: TABLE_VIEW_CELL_IDENTIFIER) as? PopOverVCTableViewCell else {
            return UITableViewCell()
        }
        
        let actionButtonDataItem: ActionButtons
        switch indexPath.section {
        case 0:
            let buttonName = actionButtonData.settingButtons[indexPath.row]
            actionButtonDataItem = ActionButtons(buttonName: buttonName, isCheckMarked: false)
        case 1:
            actionButtonDataItem = actionButtonData.sortedButtons[indexPath.row]
        default:
            return UITableViewCell()
        }
        
        let isAccessoryType = cell.fullFillButtonNames(actionButtonDataItem)
        cell.accessoryType = isAccessoryType ? .checkmark : .none
        
        if actionButtonDataItem.buttonName == .folder || actionButtonDataItem.buttonName == .files || actionButtonDataItem.buttonName == .premium {
            cell.premiumIconImageView.image = premiumIconImage?.withConfiguration(UIImage.SymbolConfiguration(scale: .medium))
        }
        
        return cell
    }
    
    
    
}


//MARK: - UITableViewDelegate Methods
extension PopOverViewController: UITableViewDelegate{
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 1 {
            return 5
        }
        else{
            return 0
        }
    
    }
    
//    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
//        if section == 1{
//            return " "
//        }
//        return nil
//    }
//    
//    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
//        return 0
//    }
    
    // Override the footer height for specific sections
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 1 {
            let headerView = UIView()
//            headerView.frame = CGRect(x: 15, y: 0, width: tableView.frame.size.width, height: 5)
            headerView.backgroundColor = .systemGray
            return headerView
        }
        return nil
        
    }
    
    // Provide a footer view if needed
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return nil
    }
    
     
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedButtonData: ActionButtons
        
        // Determine which section and row to access
        switch indexPath.section {
        case 0:
            // Section 0: Access settingButtons
            let buttonName = actionButtonData.settingButtons[indexPath.row]
            selectedButtonData = ActionButtons(buttonName: buttonName, isCheckMarked: false)
        case 1:
            // Section 1: Access sortedButtons
            selectedButtonData = actionButtonData.sortedButtons[indexPath.row]
        default:
            return
        }
//        let selectedButtonData = actionButtonData[indexPath.row]
        switch selectedButtonData.buttonName{
        case .folder:
            if !isSubscribed! && totalFolder >= 2{
                unlockPremium()
            }
            else{
                createNewFolder()
            }
            
        case .files:
            addFilesPhoneGalleryToDocumentDirectory()
            
        case .name:
            sortFilesToNameWise(for: selectedButtonData.buttonName)
            
        case .kind:
            sortFilesToKindWise(for: selectedButtonData.buttonName)
            
        case .size:
            sortFilesBySizeWise(for: selectedButtonData.buttonName)
            
        case .password:
            changePassword()
            
        case .premium:
            unlockPremium()
            
        case .select:
            selectItems()
        }
    }
}
