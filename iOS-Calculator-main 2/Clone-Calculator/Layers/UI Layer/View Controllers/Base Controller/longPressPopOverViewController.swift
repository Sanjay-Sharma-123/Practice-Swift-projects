//
//  longPressPopOverViewController.swift
//  Clone-Calculator
//
//  Created by Zencolor on 08/05/24.
//

import Foundation
import UIKit
import MBProgressHUD
//MARK: - LongPressPopOverVCDelegate Protocol
protocol LongPressPopOverVCDelegate: AnyObject{
    func handleLongPressPopOverButtonAction(button: PopOverButtons, path: Content)
}

//MARK: - Enumaration of longPressPopOverViewController
enum PopOverButtons: String{
    case rename = "rename"
    case duplicate = "duplicate"
    case copy = "copy"
    case move = "move"
    case delete = "delete"
    case encrypt = "encrypt"
    case decrypt = "decrypt"
    case create = "apply password"
    case update = "update password"
    case remove = "remove password"
    case share = "share"
}

enum ButtonImages: String{
    case rename = "pencil"
    case duplicate = "plus.square.on.square"
    case copy = "doc.on.doc"
    case move = "folder"
    case delete = "trash"
    case encrypt = "lock.doc"
    case decrypt = "lock.slash"
    case create_password = "lock"
    case update_password = "lock.rotation"
    case remove_password = "lock.open"
    case share = "square.and.arrow.up"
}


//MARK: - Structure for the button name and the button image name
struct btnNameImageName{
    let btnType: PopOverButtons
    let btnImageName: ButtonImages
    let imageColor: UIColor
    init(btnType: PopOverButtons, btnImageName: ButtonImages, imageColor: UIColor = .red) {
        self.btnType = btnType
        self.btnImageName = btnImageName
        self.imageColor = imageColor
    }
    
}

//MARK: - longPressPopOverViewController Class
class longPressPopOverViewController: UIViewController {
    
    
    //MARK: - IBOutlet Declarations
    //Table view
    @IBOutlet var tableView: UITableView!
    
    
    //MARK: - Variable Declarations
    var buttonData = [
        btnNameImageName(btnType: PopOverButtons.rename, btnImageName: ButtonImages.rename),
        btnNameImageName(btnType: PopOverButtons.duplicate, btnImageName: ButtonImages.duplicate),
        btnNameImageName(btnType: PopOverButtons.copy, btnImageName: ButtonImages.copy),
        btnNameImageName(btnType: PopOverButtons.move, btnImageName: ButtonImages.move),
        btnNameImageName(btnType: PopOverButtons.decrypt, btnImageName: ButtonImages.decrypt),
        btnNameImageName(btnType: PopOverButtons.encrypt, btnImageName: ButtonImages.encrypt),
        btnNameImageName(btnType: PopOverButtons.create, btnImageName: ButtonImages.create_password),
        btnNameImageName(btnType: PopOverButtons.update, btnImageName: ButtonImages.update_password),
        btnNameImageName(btnType: PopOverButtons.remove, btnImageName: ButtonImages.remove_password),
        btnNameImageName(btnType: PopOverButtons.share, btnImageName: ButtonImages.share),
        btnNameImageName(btnType: PopOverButtons.delete, btnImageName: ButtonImages.delete)
    ]
    
    let LONG_PRESS_POP_OVER_CELL = "longPressCell"
    var delegate: LongPressPopOverVCDelegate?
    var folderUrl: Content?
    let cellHeight = 50
    
    
    //MARK: - LifeCycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        //For tableView background color
        tableView.backgroundColor = UIColor.white
        
        //Register longPressPopOverTableViewCell Nib file in the tableView of the longPressPopOverViewController
        tableView.register(UINib(nibName: "longPressPopOverTableViewCell", bundle: nil), forCellReuseIdentifier: LONG_PRESS_POP_OVER_CELL)
        
       
        //Confirm Uitableview delegate to longPressPopOverViewController
        tableView.dataSource = self
        tableView.delegate = self
        
        //Update buttonData array
        updateButtonData()
        preferredContentSize = CGSize(width: 230, height: (buttonData.count) * cellHeight)
        //Reload the tableView data
        tableView.reloadData()
    }
    
    
    //MARK: - User Defined Methods
    
    func updateButtonData() {
        guard let url = folderUrl else { return }
        
        let fileExtention = url.path.pathExtension
        
        let isFolderProtected = url.isProtected
        
        if fileExtention == "enci" || fileExtention == "encf"{
            buttonData.removeAll { $0.btnType == .encrypt }
            buttonData.removeAll { $0.btnType == .create }
            buttonData.removeAll { $0.btnType == .update }
            buttonData.removeAll { $0.btnType == .remove }
        }
        else if fileExtention == "" && isFolderProtected == false{
            buttonData.removeAll { $0.btnType == .update}
            buttonData.removeAll { $0.btnType == .remove }
            buttonData.removeAll { $0.btnType == .decrypt }
        }
        else if fileExtention == "" && isFolderProtected == true{
            buttonData.removeAll { $0.btnType == .create }
            buttonData.removeAll { $0.btnType == .decrypt }
        }
        else{
            buttonData.removeAll { $0.btnType == .decrypt }
            buttonData.removeAll { $0.btnType == .create }
            buttonData.removeAll { $0.btnType == .update }
            buttonData.removeAll { $0.btnType == .remove }
        }
        

    }
}

//MARK: - UITableViewDataSource Methods
extension longPressPopOverViewController: UITableViewDataSource{
 //How many number of rows in section the table view
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        buttonData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: LONG_PRESS_POP_OVER_CELL, for: indexPath) as? longPressPopOverTableViewCell else{
            return UITableViewCell()
        }
    
        let buttonDataIndex = buttonData[indexPath.row]

        cell.configureLabel(button: buttonDataIndex)
        return cell
    }
}


//MARK: - UITableViewDelegate Methods
extension longPressPopOverViewController: UITableViewDelegate{
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let folderPath = folderUrl {
            dismiss(animated: true){
                self.delegate?.handleLongPressPopOverButtonAction(button: self.buttonData[indexPath.row].btnType, path: folderPath)
            }
        }
    }
  
}



