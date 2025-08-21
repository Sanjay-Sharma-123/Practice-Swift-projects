//
//  CustomPopoverPresentationControllerDelegate.swift
//  Clone-Calculator
//
//  Created by Zencolor on 23/04/24.
//

import UIKit

class CustomPopoverPresentationControllerDelegate: NSObject, UIPopoverPresentationControllerDelegate {
    // Calculate the frame for the popover
    func adaptivePresentationStyle(for controller: UIPresentationController, traitCollection: UITraitCollection) -> UIModalPresentationStyle {
        return .none
    }
    
    func presentationController(_ controller: UIPresentationController, viewControllerForAdaptivePresentationStyle style: UIModalPresentationStyle) -> UIViewController? {
        let presentedViewController = controller.presentedViewController
        let navigationController = UINavigationController(rootViewController: presentedViewController)
        let doneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(dismissPopover))
        presentedViewController.navigationItem.rightBarButtonItem = doneButton
        return navigationController
    }
    
    func prepareForPopoverPresentation(_ popoverPresentationController: UIPopoverPresentationController) {
        // Set the desired size for the popover
        popoverPresentationController.presentedViewController.preferredContentSize = CGSize(width: 200, height: 80)
    }
    
    // Dismiss the popover when "Done" button is tapped
    @objc func dismissPopover() {
        guard let viewController = UIApplication.shared.keyWindow?.rootViewController?.presentedViewController else { return }
        viewController.dismiss(animated: true, completion: nil)
    }
//    @IBAction func settingButton(_ sender: UIBarButtonItem) {
//        guard let popOverVC = storyboard?.instantiateViewController(withIdentifier: "popovervc") as? PopOverViewController else {
//            return
//        }
//        
//        popOverVC.modalPresentationStyle = .popover
//        popOverVC.popoverPresentationController?.delegate = customPopoverDelegate
//        popOverVC.popoverPresentationController?.barButtonItem = settingIcon
//        
//        present(popOverVC, animated: true, completion: nil)
//    }
}
