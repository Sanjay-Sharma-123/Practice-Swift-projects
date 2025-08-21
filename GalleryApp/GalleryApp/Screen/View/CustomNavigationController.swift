//
//  CustomNavigationController.swift
//  GalleryApp
//
//  Created by Zencolor on 08/04/24.
//

import UIKit

class CustomNavigationController: UINavigationController, UINavigationControllerDelegate {
    let customTransitionAnimator = CustomTransitionAnimator()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.delegate = self
    }
    
    // MARK: - UINavigationControllerDelegate
    
    func navigationController(_ navigationController: UINavigationController, animationControllerFor operation: UINavigationController.Operation, from fromVC: UIViewController, to toVC: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return customTransitionAnimator
    }
}
