//
//  CustomDismissTransitionAnimator.swift
//  GalleryApp
//
//  Created by Zencolor on 09/04/24.
//

import UIKit


class CustomDismissTransitionAnimator: NSObject, UIViewControllerAnimatedTransitioning {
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
        containerView.insertSubview(toVC.view, belowSubview: fromVC.view)
        UIView.animate(withDuration: duration, delay: 0, usingSpringWithDamping: 2.0, initialSpringVelocity: 2,options: .curveLinear, animations: {
            fromVC.view.transform = CGAffineTransform(scaleX: 0.001, y: 0.001)
        }, completion: { _ in
            
            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
            //fromVC.view.removeFromSuperview()
            
        })
        
        //                UIView.animate(withDuration: duration, animations: {
        //                    // Final position of the 'to' view
        //                    fromVC.view.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
        //
        //                }, completion: { _ in
        //                    transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
        //                })
    }
}

