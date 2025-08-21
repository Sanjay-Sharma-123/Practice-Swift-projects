//
//  CustomTransitionAnimator.swift
//  GalleryApp
//
//  Created by Zencolor on 05/04/24.
//

import UIKit

class CustomTransitionAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    let duration: TimeInterval = 0.5
    
    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        return duration
    }
    
    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        guard let fromVC = transitionContext.viewController(forKey: .from),
              let toVC = transitionContext.viewController(forKey: .to) else {
            transitionContext.completeTransition(false)
            return
        }
        
        let containerView = transitionContext.containerView
        containerView.addSubview(toVC.view)
        toVC.view.transform = CGAffineTransform(scaleX: 0, y: 0)
        UIView.animate(withDuration: duration, delay: 0, usingSpringWithDamping: 2.0, initialSpringVelocity: 2,options: .curveLinear, animations: {
            toVC.view.transform = CGAffineTransform(scaleX: 1, y: 1)
        }, completion: { _ in
            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
        })
        
        //        UIView.animate(withDuration: duration, animations: {
        //            // Final position of the 'to' view
        //
        //        }, completion: { _ in
        //            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
        //        })
    }
}
