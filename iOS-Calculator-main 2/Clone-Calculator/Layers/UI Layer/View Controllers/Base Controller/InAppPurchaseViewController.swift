//
//  InAppPurchaseViewController.swift
//  Clone-Calculator
//
//  Created by Zencolor on 09/07/24.
//


//MARK: - Frameworks Declarations
import UIKit



//MARK: - Enumuration Declarations
enum cellTitleName: String{
    case unlimitedFolders = "Unlimited Folders"
    case folderProtection = "Folder Protection"
    case encryption = "Encryption"
    case adFreeExperience = "Ad Free Experience"
    case addUnlimitedFiles = "Add Unlimited Images & Videos"
}


enum cellTitleImageName: String{
    case adFreeExperience = "video.bubble"
    case unlimitedFolders = "infinity"
    case folderProtection = "lock.shield"
    case encryption = "lock.doc"
    case unlimitedFiles = "photo.tv"
}

enum cellTitleDescription: String{
    case unlimitedFolders =  "No restrictions on the number of folders you can create."
    
    case folderProtection = "Secure your important files and sensitive data with our Folder Protection Subscription Service."
    
    case encryption = "Ensure the safety and privacy of your digital assets with our advanced encryption services. Our solution provides robust encryption for a wide range of file types, including folders, images, videos, and PDF files."
    
    case adFreeExperience = "Your time is valuable, get premium and stop seeing ads!"
    
    case adUnlimetedFiles = "Add Unlimited images and videos in secure vault."
}



//MARK: - Structure Declaration
struct inAppPurchaseDescription{
    let titleName: cellTitleName
    let titleImageName: cellTitleImageName
    let titleDescription: cellTitleDescription
    
    init(titleName: cellTitleName, titleImageName: cellTitleImageName, titleDescription: cellTitleDescription) {
        self.titleName = titleName
        self.titleImageName = titleImageName
        self.titleDescription = titleDescription
    }
}


//MARK: - InAppPurchaseViewController Class 
class InAppPurchaseViewController: UIViewController {

    
    //MARK: - IBOutlet Declarations
    @IBOutlet var xMarkButton: UIButton!
    @IBOutlet var inAppPurchaseDetailsTableView: UITableView!
    @IBOutlet var segmentView: UIView!
    @IBOutlet var segmentedControl:  UISegmentedControl!
    @IBOutlet var startPlanButton: UIButton!
    
    
    
    //MARK: - Variable Declaration
    let IN_APP_PURCHASE_REUSE_IDENTIFIER = "inapppurchase"
    var inAppPurchaseDetails  =  [
        inAppPurchaseDescription(titleName: .adFreeExperience, titleImageName: .adFreeExperience, titleDescription: .adFreeExperience),
        inAppPurchaseDescription(titleName: .unlimitedFolders, titleImageName: .unlimitedFolders, titleDescription: .unlimitedFolders),
        inAppPurchaseDescription(titleName: .encryption, titleImageName: .encryption, titleDescription: .encryption),
        inAppPurchaseDescription(titleName: .folderProtection, titleImageName: .folderProtection, titleDescription: .folderProtection),
        inAppPurchaseDescription(titleName: .addUnlimitedFiles, titleImageName: .unlimitedFiles, titleDescription: .adUnlimetedFiles)
    ]
    
    
  
    //MARK: - Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        //Background color will appear only within the rounded(corner radius) rectangle
//        segmentView.clipsToBounds = true
//        // Create a rounded mask layer
//        let maskLayer = CAShapeLayer()
//        maskLayer.path = UIBezierPath(roundedRect: segmentView.bounds, cornerRadius: 15).cgPath
//        
//        // Apply the mask to the view
//        segmentView.layer.mask = maskLayer
        // Add gradient to the view controller's view
        let gradientLayer = CAGradientLayer.gradientLayer(frame: view.bounds)
        view.layer.insertSublayer(gradientLayer, at: 0)
        let segmentGradientLayer = CAGradientLayer.segmentGradientLayer(frame: segmentView.bounds)
        segmentView.layer.insertSublayer(segmentGradientLayer, at: 0)
        inAppPurchaseDetailsTableView.backgroundColor = UIColor.clear
 

        self.segmentViewActions()
        addPremiumIconAndLabelTableHeader()
        
        self.inAppPurchaseDetailsTableView.dataSource = self

        self.inAppPurchaseDetailsTableView.register(UINib(nibName: "InAppPurchaseTableViewCell", bundle: nil), forCellReuseIdentifier: IN_APP_PURCHASE_REUSE_IDENTIFIER)
        
        
    }
    
    
    
    //MARK: -  User Defined Functions
    
    func segmentViewActions(){
        self.startPlanButton.layer.cornerRadius = 17.5
        self.startPlanButton.backgroundColor = UIColor.todayGradientFutureEnd
        self.startPlanButton.tintColor = .white
        self.segmentView.layer.borderWidth = 0.1
        self.segmentView.layer.cornerRadius = 15
        self.segmentView.backgroundColor = .white
        segmentedControl.backgroundColor  = UIColor.todayGradientFutureBegin
        segmentedControl.selectedSegmentTintColor = UIColor.todayGradientFutureEnd
        
        
        // Clear segment titles since we will add custom views
        segmentedControl.setTitle("", forSegmentAt: 0)
        segmentedControl.setTitle("", forSegmentAt: 1)
        
        // Customize the first segment
        let segment0Label1 = UILabel()
        segment0Label1.text = "MONTHLY"
        segment0Label1.font = UIFont.boldSystemFont(ofSize: 17)
        segment0Label1.textAlignment = .center
        segment0Label1.textColor = UIColor.white
    
        let segment0Label2 = UILabel()
        segment0Label2.text = "₹ 20"
        segment0Label2.font = UIFont.boldSystemFont(ofSize: 16)
        segment0Label2.textAlignment = .center
        segment0Label2.textColor = UIColor.white
        
        let segment0StackView = UIStackView(arrangedSubviews: [segment0Label1, segment0Label2])
        segment0StackView.axis = .vertical
        segment0StackView.alignment = .center
        segment0StackView.distribution = .fill

        
        // Customize the second segment
        let segment1Label1 = UILabel()
        segment1Label1.text = "YEARLY"
        segment1Label1.font = UIFont.boldSystemFont(ofSize: 17)
        segment1Label1.textAlignment = .center
        segment1Label1.textColor = UIColor.white
        
        
        let segment1Label2 = UILabel()
        segment1Label2.text = "₹99 per year"
        segment1Label2.font = UIFont.systemFont(ofSize: 14)
        segment1Label2.textAlignment = .center
        segment1Label2.textColor = UIColor.white
        
        
        let segment1Label3 = UILabel()
        segment1Label3.text = "₹8.25/month"
        segment1Label3.font = UIFont.boldSystemFont(ofSize: 16)
        segment1Label3.textAlignment = .center
        segment1Label3.textColor = UIColor.white
        
        let segment1StackView = UIStackView(arrangedSubviews: [segment1Label1, segment1Label2, segment1Label3])
        segment1StackView.axis = .vertical
        segment1StackView.alignment = .center
        segment1StackView.distribution = .fill
        segmentedControl.layoutIfNeeded()
        
        let segmentWidth = segmentedControl.bounds.width / CGFloat(segmentedControl.numberOfSegments)
        
        segment0StackView.translatesAutoresizingMaskIntoConstraints = false
        segmentedControl.addSubview(segment0StackView)
        NSLayoutConstraint.activate([
            segment0StackView.leadingAnchor.constraint(equalTo: segmentedControl.leadingAnchor, constant: 0),
            segment0StackView.centerYAnchor.constraint(equalTo: segmentedControl.centerYAnchor),
            segment0StackView.widthAnchor.constraint(equalToConstant: segmentWidth),
            
        ])
        segment1StackView.translatesAutoresizingMaskIntoConstraints = false
        segmentedControl.addSubview(segment1StackView)
        NSLayoutConstraint.activate([
            segment1StackView.trailingAnchor.constraint(equalTo: segmentedControl.trailingAnchor, constant: 0),
            segment1StackView.centerYAnchor.constraint(equalTo: segmentedControl.centerYAnchor),
            segment1StackView.widthAnchor.constraint(equalToConstant: segmentWidth),
            
        ])
    }
    
    
    func addPremiumIconAndLabelTableHeader(){
        let headerView = UIView(frame: CGRect(x: 0, y: 0, width: view.frame.size.width, height: 200))
        
        let premiumIcon = UIImageView()
        if let image = UIImage(named: "icons8-in-app-purchase-35"){
            premiumIcon.image = image.withRenderingMode(.alwaysTemplate)
            premiumIcon.tintColor = UIColor.white
        }
        // Add the height and width constraints for premiumIcon
        premiumIcon.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            premiumIcon.heightAnchor.constraint(equalToConstant: 150),
            premiumIcon.widthAnchor.constraint(equalToConstant: 150)
        ])
        
        let premiumLabel = UILabel()
        premiumLabel.text = "Unlock Premium"
        premiumLabel.font = UIFont.boldSystemFont(ofSize: 21)
        premiumLabel.textAlignment = .left
        premiumLabel.textColor = UIColor.white
        
        
        let premiumStackView = UIStackView(arrangedSubviews: [premiumIcon, premiumLabel])
        premiumStackView.axis = .vertical
        premiumStackView.alignment = .center
        premiumStackView.distribution = .fill
        
        // Add constraints to premiumLabel
        premiumLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            premiumLabel.leadingAnchor.constraint(equalTo: premiumStackView.leadingAnchor, constant: 0),
            premiumLabel.trailingAnchor.constraint(equalTo: premiumStackView.trailingAnchor, constant: 0)
        ])
        
        premiumStackView.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(premiumStackView)
        
        NSLayoutConstraint.activate([
            premiumStackView.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            premiumStackView.centerYAnchor.constraint(equalTo: headerView.centerYAnchor)
        ])
        
        
        self.inAppPurchaseDetailsTableView.tableHeaderView = headerView
        
        let footerView = UIView(frame: CGRect(x: 0, y: 0, width: view.bounds.width, height: 50))
        self.inAppPurchaseDetailsTableView.tableFooterView = footerView
    }
    
    func monthlySegmentAction(){
        print("Monthly segment choose")
    }
    
    func yearlySegmentAction(){
        
    }
    
    
    //MARK: - IBAction Methods
    @IBAction func cancelPopOver(_ sender: UIButton){
        dismiss(animated: true)
    }
    
    
    @IBAction func startPlanButtonTapped(_ sender: UIButton){
        switch segmentedControl.selectedSegmentIndex{
        case 0:
            print("User want to buy Monthly plan.")
            
        case 1:
            print("User want to buy Yearly plan.")
            
        default:
            break;
        }
    }
    
    @IBAction func segmentControlAction(_ sender: UISegmentedControl){
        switch segmentedControl.selectedSegmentIndex{
        case 0:
            monthlySegmentAction()
            
        case 1:
            yearlySegmentAction()
            
        default:
            break;
        }
    }
    

}



//MARK: - UITableView Data Source  Methods
extension InAppPurchaseViewController: UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        inAppPurchaseDetails.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = inAppPurchaseDetailsTableView.dequeueReusableCell(withIdentifier: IN_APP_PURCHASE_REUSE_IDENTIFIER, for: indexPath) as? InAppPurchaseTableViewCell else{
            return UITableViewCell()
        }
        cell.backgroundColor = UIColor.clear
        cell.tintColor = UIColor.white
        cell.title.textColor = UIColor.white
        cell.descrption.textColor = UIColor.white
        cell.descrption.numberOfLines = 0
        cell.configureDetails(details: inAppPurchaseDetails[indexPath.row])
        return cell
    }
}
